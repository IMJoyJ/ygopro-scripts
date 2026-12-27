--オルフェゴール・オーケストリオン
-- 效果：
-- 包含「自奏圣乐」怪兽的效果怪兽2只以上
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：连接状态的这张卡不会被战斗·效果破坏。
-- ②：以除外的3只自己的机械族怪兽为对象才能发动。那些怪兽回到卡组。对方场上有连接状态的表侧表示怪兽存在的场合，那些怪兽攻击力·守备力变成0，效果无效化。
function c3134857.initial_effect(c)
	-- 添加连接召唤手续：需要2只以上效果怪兽，且其中至少包含1只「自奏圣乐」怪兽
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),2,99,c3134857.lcheck)
	c:EnableReviveLimit()
	-- ①：连接状态的这张卡不会被战斗·效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetCondition(c3134857.indcon)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	c:RegisterEffect(e2)
	-- ②：以除外的3只自己的机械族怪兽为对象才能发动。那些怪兽回到卡组。对方场上有连接状态的表侧表示怪兽存在的场合，那些怪兽攻击力·守备力变成0，效果无效化。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(3134857,0))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,3134857)
	e3:SetCondition(c3134857.tdcon1)
	e3:SetTarget(c3134857.tdtg)
	e3:SetOperation(c3134857.tdop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetHintTiming(TIMING_DAMAGE_STEP,TIMING_DAMAGE_STEP+TIMINGS_CHECK_MONSTER)
	e4:SetCondition(c3134857.tdcon2)
	c:RegisterEffect(e4)
end
-- 连接素材附加检查：素材组g中必须至少存在1只字段为0x11b（「自奏圣乐」）的怪兽
function c3134857.lcheck(g)
	return g:IsExists(Card.IsLinkSetCard,1,nil,0x11b)
end
-- ①效果的适用条件：这张卡处于连接状态（被连接箭头指向或自身指向其他怪兽）
function c3134857.indcon(e)
	return e:GetHandler():IsLinkState()
end
-- 常规起动版②效果的发动条件：未受到「自奏圣乐的通天塔」(90351981)等赋予的二速化影响时才能作为起动效果发动
function c3134857.tdcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己是否未受「自奏圣乐的通天塔」(90351981)赋予的二速化效果影响
	return not aux.IsCanBeQuickEffect(e:GetHandler(),tp,90351981)
end
-- 诱发即时版②效果的发动条件：处于非伤害计算阶段且受到「自奏圣乐的通天塔」(90351981)等赋予的二速化影响时才能发动
function c3134857.tdcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 同时检查伤害步骤合法性(aux.dscon)及是否处于「自奏圣乐的通天塔」(90351981)赋予的二速化状态
	return aux.dscon(e,tp,eg,ep,ev,re,r,rp) and aux.IsCanBeQuickEffect(e:GetHandler(),tp,90351981)
end
-- 回卡组对象过滤器：必须是表侧表示除外、机械族且能够返回卡组的怪兽
function c3134857.tdfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_MACHINE) and c:IsAbleToDeck()
end
-- ②效果的取对象及操作信息设置：检查并选择自己除外区3张满足条件的怪兽作为对象，声明回卡组操作信息
function c3134857.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and c3134857.tdfilter(chkc) end
	-- 发动合法性检查：自己除外区至少存在3只可作为对象的表侧机械族怪兽
	if chk==0 then return Duel.IsExistingTarget(c3134857.tdfilter,tp,LOCATION_REMOVED,0,3,nil) end
	-- 提示玩家选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己除外区精确选择3只满足条件的怪兽作为当前连锁的对象
	local g=Duel.SelectTarget(tp,c3134857.tdfilter,tp,LOCATION_REMOVED,0,3,3,nil)
	-- 设置当前连锁的回卡组操作信息（数量3，对象为选中的g）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,3,0,0)
end
-- 受减益影响的对方怪兽过滤器：处于连接状态且为表侧表示的怪兽
function c3134857.atkfilter(c)
	return c:IsLinkState() and c:IsFaceup()
end
-- ②效果的处理函数：将仍与效果保持联系的对象怪兽洗回卡组，若至少有1只实际进入卡组或额外卡组，则将对方场上所有连接状态的表侧表示怪兽攻守变为0并无效其效果
function c3134857.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 取得当前连锁对象中仍与本效果保持联系的卡片组
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 将对象怪兽洗回卡组/额外卡组，且确认实际有至少1只成功回到卡组或额外卡组
	if tg:GetCount()>0 and Duel.SendtoDeck(tg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 and tg:IsExists(Card.IsLocation,1,nil,LOCATION_DECK+LOCATION_EXTRA) then
		-- 获取对方场上所有处于连接状态的表侧表示怪兽
		local g=Duel.GetMatchingGroup(c3134857.atkfilter,tp,0,LOCATION_MZONE,nil)
		local c=e:GetHandler()
		local tc=g:GetFirst()
		while tc do
			-- 那些怪兽攻击力变成0
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_SET_ATTACK_FINAL)
			e1:SetValue(0)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			-- 那些怪兽守备力变成0
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
			e2:SetValue(0)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e2)
			-- 那些怪兽效果无效化（赋予EFFECT_DISABLE）
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_DISABLE)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e3)
			-- 那些怪兽发动的效果无效化（赋予EFFECT_DISABLE_EFFECT；注：缺少SetValue(RESET_TURN_SET)会导致该怪兽后续发动的效果生成的EFFECT_DISABLE_CHAIN在变成里侧表示时无法正确重置，见第91行诊断）
			local e4=Effect.CreateEffect(c)
			e4:SetType(EFFECT_TYPE_SINGLE)
			-- [真实脚本缺陷 / YGO307] e4(EFFECT_DISABLE_EFFECT)缺少e4:SetValue(RESET_TURN_SET)。经核查ocgcore/processor.cpp:2065与4114，怪兽在受此效果影响期间发动效果时，引擎会生成EFFECT_DISABLE_CHAIN并将reset_flag设为RESET_EVENT | deffect->get_value()（或再加RESET_CHAIN）；缺少SetValue(RESET_TURN_SET)会导致get_value()返回0，若该怪兽发动效果后被变为里侧表示，按规则效果应不再被无效，但脚本中EFFECT_DISABLE_CHAIN不会重置而继续错误地无效该连锁。正确写法应补充e4:SetValue(RESET_TURN_SET)。
			e4:SetCode(EFFECT_DISABLE_EFFECT)
			e4:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e4)
			tc=g:GetNext()
		end
	end
end
