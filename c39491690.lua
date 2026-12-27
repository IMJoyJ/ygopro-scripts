--アザミナ・アーフェス
-- 效果：
-- 这个卡名在规则上也当作「白森林」卡使用。这个卡名的①②的效果1回合各能使用1次。
-- ①：以最多有自己的场上·墓地的恶魔族·幻想魔族·魔法师族的融合·同调怪兽数量的场上的卡为对象才能发动。那些卡回到手卡。
-- ②：这张卡为让怪兽的效果发动而被送去墓地的场合才能发动。这张卡在自己场上盖放。
local s,id,o=GetID()
-- 注册卡片效果：包括①发动场上的卡回到手卡的取对象通常陷阱效果e1，以及②因怪兽效果发动的代价被送去墓地时将自身盖放的诱发选发效果e2。注：卡片原文「这个卡名在规则上也当作「白森林」卡使用。」属于字段规则（在cdb字段/setcode中处理，脚本中无需额外代码）。
function s.initial_effect(c)
	-- 对应效果原文：「这个卡名的①……的效果1回合各能使用1次。①：以最多有自己的场上·墓地的恶魔族·幻想魔族·魔法师族的融合·同调怪兽数量的场上的卡为对象才能发动。那些卡回到手卡。」
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 对应效果原文：「这个卡名的……②的效果1回合各能使用1次。②：这张卡为让怪兽的效果发动而被送去墓地的场合才能发动。这张卡在自己场上盖放。」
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
-- 计数用过滤函数：判定卡片是否为表侧表示（或在墓地等公开状态，IsFaceupEx）、种族属于恶魔族·幻想魔族·魔法师族之一、且类型为融合或同调怪兽。
function s.cfilter(c)
	return c:IsFaceupEx() and c:IsRace(RACE_FIEND+RACE_ILLUSION+RACE_SPELLCASTER)
		and c:IsType(TYPE_FUSION+TYPE_SYNCHRO)
end
-- ①效果的目标选择与发动检查函数：统计自己场上·墓地符合条件的怪兽数量ct作为对象上限，发动时选择1~ct张场上可回手卡的卡为对象并登记操作信息（注意chkc分支存在漏排除自身的脚本缺陷）。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 统计自己怪兽区域与墓地（LOCATION_MZONE+LOCATION_GRAVE, 0）中满足cfilter条件的怪兽数量，作为本次最多能选择的对象数ct。
	local ct=Duel.GetMatchingGroupCount(s.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,nil)
	-- 【真实脚本缺陷 / YGO304】对象转移校验 if chkc then 仅检查了 chkc:IsOnField() and chkc:IsAbleToHand()，漏写了自身排除条件（chkc~=e:GetHandler()），与同函数 Duel.IsExistingTarget / Duel.SelectTarget 排除自身不一致。实际影响：遇到「暗迁士 黑曜」等转移对象效果时，对象转移校验可能错误地把正在发动中的这张通常陷阱卡自身判定为合法对象。正确写法应补充 and chkc~=e:GetHandler()。
	if chkc then return chkc:IsOnField() and chkc:IsAbleToHand() end
	-- chk==0发动前检查：确认符合条件的怪兽数量ct大于0，且双方场上除这张卡自身外存在至少1张可返回手卡并可成为对象的卡。
	if chk==0 then return ct>0 and Duel.IsExistingTarget(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 向自己发送选择提示信息：请选择要返回手牌的卡（HINTMSG_RTOHAND）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让自己在双方场上除这张卡自身外选择1~ct张可返回手卡的卡作为本效果的对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,e:GetHandler())
	-- 向引擎登记本连锁的操作信息：预计将所选对象卡片组g（数量为g:GetCount()）返回手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,g:GetCount(),0,0)
end
-- ①效果的处理函数：从连锁对象中筛选出仍与本效果有联系的卡，若数量大于0则以效果原因全部返回手卡。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁在发动时选取的所有对象卡片组（CHAININFO_TARGET_CARDS）。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tg=g:Filter(Card.IsRelateToEffect,nil,e)
	if tg:GetCount()>0 then
		-- 以效果原因（REASON_EFFECT）将仍与本效果有联系的对象卡返回各自持有者的手卡。
		Duel.SendtoHand(tg,nil,REASON_EFFECT)
	end
end
-- ②效果的发动条件检查：确认这张卡是以代价原因（REASON_COST）被送去墓地，且关联效果re是已发动的效果（IsActivated）并且属于怪兽效果（TYPE_MONSTER）。
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_COST) and re:IsActivated() and re:IsActiveType(TYPE_MONSTER)
end
-- ②效果的发动检查与信息登记：chk==0时确认这张卡可被盖放（IsSSetable），发动时登记涉及离墓地的操作信息（CATEGORY_LEAVE_GRAVE）。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsSSetable() end
	-- 向引擎登记操作信息：本效果将操作墓地中的这张卡自身（用于配合王家长眠之谷等效果的判定）。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0)
end
-- ②效果的处理函数：若这张卡仍与本效果有联系且不受王家长眠之谷等墓地封锁影响，则将其盖放在自己场上。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡与本效果保持联系且通过NecroValleyFilter判定后，调用Duel.SSet将其盖放至自己场上。
	if c:IsRelateToEffect(e) and aux.NecroValleyFilter()(c) then Duel.SSet(tp,c) end
end
