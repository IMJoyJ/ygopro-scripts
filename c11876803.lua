--Lunalight Scarlet Tiger
-- 效果：
-- 自己把「月光」怪兽的效果发动的场合（伤害步骤除外）：可以把这张卡从手卡特殊召唤，那之后，这个效果是在对方发动过卡的效果的回合发动的场合，可以从自己的卡组·墓地把1张「融合」加入手卡。
-- 这张卡被卡的效果送去墓地的场合：可以从自己的额外卡组（表侧）·墓地把1只5星以外的「月光」怪兽特殊召唤，这个效果特殊召唤的怪兽不能把效果发动。
-- 「月光绯虎」的每个效果1回合各能使用1次。
local s,id,o=GetID()
-- 初始化「月光绯虎」的卡片效果：登记「融合」卡名关联，注册①、②两个各自每回合1次的诱发选发效果，并设置用于记录对方是否发动过效果的自定义计数器
function s.initial_effect(c)
	-- 记录本卡文本记载了「融合」（24094653）卡名，供卡组检索/关联卡片判定使用
	aux.AddCodeList(c,24094653)
	-- 自己把「月光」怪兽的效果发动的场合（伤害步骤除外）：可以把这张卡从手卡特殊召唤，那之后，这个效果是在对方发动过卡的效果的回合发动的场合，可以从自己的卡组·墓地把1张「融合」加入手卡。「月光绯虎」的每个效果1回合各能使用1次。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这张卡被卡的效果送去墓地的场合：可以从自己的额外卡组（表侧）·墓地把1只5星以外的「月光」怪兽特殊召唤，这个效果特殊召唤的怪兽不能把效果发动。「月光绯虎」的每个效果1回合各能使用1次。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon2)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
	-- 注册自定义活动计数器（ACTIVITY_CHAIN），aux.FALSE 使所有效果发动均被计入，用于判断本回合对方是否发动过卡的效果
	Duel.AddCustomActivityCounter(id,ACTIVITY_CHAIN,aux.FALSE)
end
-- 判断①效果的发动条件：发动效果的玩家是否为自己，且发动的是「月光」（0xdf）怪兽的效果
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==tp and re:IsActiveType(TYPE_MONSTER) and re:GetHandler():IsSetCard(0xdf)
end
-- ①效果的发动条件检查：确认自己怪兽区有空位且手卡的这张卡可以特殊召唤，并设置操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己怪兽区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计将手卡的这张卡特殊召唤（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义「融合」检索/回收的筛选条件：卡号为24094653（「融合」）且可以加入手卡
function s.thfilter(c)
	return c:IsCode(24094653) and c:IsAbleToHand()
end
-- 执行①效果处理：若这张卡仍与连锁保持联系则从手卡特召；若本回合对方发动过卡的效果，且卡组或墓地存在可不受王家长眠之谷影响的「融合」，则可选将其加入手卡
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡是否仍与当前连锁保持联系，并尝试以表侧表示特殊召唤到自己场上
	if c:IsRelateToChain() and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0
		-- 通过自定义计数器检查本回合对方（1-tp）是否发动过卡的效果
		and Duel.GetCustomActivityCount(id,1-tp,ACTIVITY_CHAIN)>0
		-- 检查卡组或墓地中是否存在至少1张满足thfilter且不受王家长眠之谷影响的「融合」
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
		-- 询问自己是否选择把「融合」加入手卡
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否把「融合」加入手卡？"
		-- 中断效果处理，使后续检索/回收「融合」视为不同时处理
		Duel.BreakEffect()
		-- 向自己发送选择要加入手卡的卡片的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 从自己卡组或墓地选择1张满足thfilter且不受王家长眠之谷影响的「融合」
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
		-- 将选定的「融合」以效果为原因加入自己手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的「融合」给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 判断②效果的发动条件：这张卡是否因卡的效果（REASON_EFFECT）被送去墓地
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_EFFECT)
end
-- 定义②效果特殊召唤怪兽的筛选条件：表侧表示（墓地或额外卡组表侧）、等级不是5星、属于「月光」（0xdf）字段、可表侧特殊召唤，且对应区域有空位
function s.spfilter(c,e,tp)
	return c:IsFaceupEx() and not c:IsLevel(5)
		and c:IsSetCard(0xdf) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
		-- 若候选怪兽在墓地，则检查自己主要怪兽区是否有至少1个空位
		and (c:IsLocation(LOCATION_GRAVE) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 若候选怪兽在额外卡组（表侧），则检查自己从额外卡组特殊召唤的可用空格数是否大于0
			or c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
end
-- ②效果的发动条件检查：确认墓地或额外卡组（表侧）存在可特殊召唤的满足条件怪兽，并设置操作信息
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地或额外卡组中是否存在至少1只满足spfilter条件的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己墓地或额外卡组将1只怪兽特殊召唤（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_EXTRA)
end
-- 执行②效果处理：选1只墓地或额外卡组表侧的5星以外「月光」怪兽表侧特殊召唤，并赋予其不能发动效果的限制及客户端提示标记
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择要特殊召唤的卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地或额外卡组选择1只满足spfilter且不受王家长眠之谷影响的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_EXTRA,0,1,1,nil,e,tp)
	-- 若选到了怪兽，则将其以表侧表示特殊召唤到自己场上并判断是否成功
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)~=0 then
		local tc=g:GetFirst()
		-- 这个效果特殊召唤的怪兽不能把效果发动（并随离场/变为里侧等标准事件重置）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_TRIGGER)
		-- 设置限制生效范围为怪兽区（【脚本缺陷/YGO302】此处注册的 e1 是 EFFECT_TYPE_SINGLE 效果但未设置 EFFECT_FLAG_SINGLE_RANGE；根据 ocgcore effect.cpp，单卡效果仅在携带 EFFECT_FLAG_SINGLE_RANGE 时才会检查 in_range，因此该 SetRange(LOCATION_MZONE) 完全不会生效。虽因附带 RESET_EVENT+RESETS_STANDARD 离场/里侧时会重置，但范围限制代码本身失效，应补上 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE) 或删除该行）
		e1:SetRange(LOCATION_MZONE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,3))  --"「月光绯虎」的效果特殊召唤"
	end
end
