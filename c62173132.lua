--罪宝の囁き
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己场上1只幻想魔族·魔法师族怪兽为对象才能发动。那只表侧表示怪兽回到手卡·额外卡组。那之后，自己的墓地·除外状态的1只幻想魔族·魔法师族怪兽特殊召唤。
-- ②：这张卡为让怪兽的效果发动而被送去墓地的场合才能发动。这张卡在自己场上盖放。
local s,id,o=GetID()
-- 注册这张卡的效果：效果①（作为速攻魔法的发动效果）与效果②（作为发动怪兽效果的代价送去墓地时盖放自身的诱发选发效果）。
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：以自己场上1只幻想魔族·魔法师族怪兽为对象才能发动。那只表侧表示怪兽回到手卡·额外卡组。那之后，自己的墓地·除外状态的1只幻想魔族·魔法师族怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"回手卡·额外卡组后特殊召唤"
	e1:SetCategory(CATEGORY_TOEXTRA+CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：这张卡为让怪兽的效果发动而被送去墓地的场合才能发动。这张卡在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.setcon)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end
-- 定义对象筛选函数 s.thfilter：判断怪兽是否为表侧表示、幻想魔族或魔法师族、可回到手卡或额外卡组、其离开后自己怪兽区有空位，且自己墓地·除外区存在可特殊召唤的幻想魔族·魔法师族怪兽。
function s.thfilter(c,e,tp)
	-- 要求卡片为表侧表示、幻想魔族或魔法师族、可回到手卡或额外卡组，且该卡离开后自己怪兽区至少有1个空位。
	return c:IsFaceup() and c:IsRace(RACE_ILLUSION+RACE_SPELLCASTER) and (c:IsAbleToHand() or c:IsAbleToExtra()) and Duel.GetMZoneCount(tp,c)>0
		-- 同时检查自己的墓地或除外区中至少存在1只满足 s.spfilter 条件的怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
end
-- 定义特殊召唤筛选函数 s.spfilter：检查怪兽是否为表侧表示或在墓地（IsFaceupEx）、种族为幻想魔族或魔法师族，且可由当前效果通常规则特殊召唤。
function s.spfilter(c,e,tp)
	return c:IsFaceupEx() and c:IsRace(RACE_ILLUSION+RACE_SPELLCASTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义效果①的发动检查与取对象函数 s.sptg：注意第38行 chkc 分支漏掉了控制者限定 chkc:IsControler(tp)（见该行诊断）。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 / YGO304】对象转移校验分支缺少 chkc:IsControler(tp) 限定：卡文①及同函数 chk==0 / SelectTarget 均限定为「自己场上」（LOCATION_MZONE, 0），但此处仅校验 chkc:IsLocation(LOCATION_MZONE) 与 s.thfilter，若遭遇转移取对象的效果，对方可将对象转移到对方场上符合条件的表侧幻想魔族·魔法师族怪兽，违背卡文限定。应改为 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.thfilter(chkc,e,tp) end。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.thfilter(chkc,e,tp) end
	-- 发动条件检查：确认自己场上存在至少1只满足 s.thfilter 且可成为对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.thfilter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向自己发送选择卡片的提示信息（提示选择要返回卡组的卡）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让自己在自己怪兽区选择1只满足 s.thfilter 的表侧怪兽作为效果①的对象。
	local g=Duel.SelectTarget(tp,s.thfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 设置当前连锁的操作信息：声明将把对象怪兽回到手卡（额外怪兽实际处理时会回额外卡组）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 定义效果①的处理函数 s.spop：确认对象有效且仍为表侧怪兽后将其回到手卡或额外卡组，成功离场且自己有空位时再从墓地·除外状态选1只幻想魔族·魔法师族怪兽特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果①发动时所取的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) or tc:IsFacedown() or not tc:IsType(TYPE_MONSTER) then return end
	-- 将对象怪兽通过效果送回手卡（额外卡组怪兽会自动回到额外卡组），若操作成功且对象确已进入手卡或额外卡组且自己怪兽区有空位，则继续后续特殊召唤处理。
	if Duel.SendtoHand(tc,nil,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_HAND+LOCATION_EXTRA) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 从自己墓地和除外区获取所有受王家长眠之谷过滤且满足 s.spfilter 的可特殊召唤怪兽。
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e,tp)
		if g:GetCount()>0 then
			-- 向自己发送选择要特殊召唤的怪兽的提示信息。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 调用 Duel.BreakEffect()，使之前的回手卡·额外卡组与之后的特殊召唤视为不同时处理（符合「那之后」文本）。
			Duel.BreakEffect()
			-- 将选中的怪兽以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- 定义效果②的发动条件 s.setcon：这张卡作为代价（REASON_COST）被送去墓地，且引发该代价的是已发动的怪兽效果。
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_COST) and re:IsActivated() and re:IsActiveType(TYPE_MONSTER)
end
-- 定义效果②的发动检查函数 s.settg：确认这张卡自身可被盖放到自己场上，并设置离开墓地的操作信息。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsSSetable() end
	-- 设置操作信息：声明将把这张卡移出墓地。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0)
end
-- 定义效果②的处理函数 s.setop：若这张卡仍与当前效果有联系，则将其盖放到自己场上。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡盖放到自己的魔法与陷阱区域。
		Duel.SSet(tp,c)
	end
end
