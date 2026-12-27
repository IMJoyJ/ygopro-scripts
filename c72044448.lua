--破滅のフォトン・ストリーム
-- 效果：
-- 自己场上有名字带有「银河眼」的怪兽存在的场合才能发动。选择场上1张卡从游戏中除外。自己场上没有「银河眼光子龙」存在的场合，这张卡不在自己回合不能发动。
function c72044448.initial_effect(c)
	-- 自己场上没有「银河眼光子龙」存在的场合，这张卡不在自己回合不能发动。①：自己场上有「银河眼」怪兽存在的场合，以场上1张卡为对象才能发动。那张卡除外。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCondition(c72044448.condition)
	e1:SetTarget(c72044448.target)
	e1:SetOperation(c72044448.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：检查怪兽是否为表侧表示的「银河眼」怪兽。
function c72044448.cfilter1(c)
	return c:IsFaceup() and c:IsSetCard(0x107b)
end
-- 过滤函数：检查卡片是否为表侧表示的「银河眼光子龙」。
function c72044448.cfilter2(c)
	return c:IsFaceup() and c:IsCode(93717133)
end
-- 发动条件函数：要求自己场上有表侧「银河眼」怪兽，且为自己回合或自己场上有表侧「银河眼光子龙」。
function c72044448.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域是否存在表侧表示的「银河眼」怪兽。
	return Duel.IsExistingMatchingCard(c72044448.cfilter1,tp,LOCATION_MZONE,0,1,nil)
		-- 检查当前是否为自己回合，或者自己场上是否存在表侧表示的「银河眼光子龙」。
		and (Duel.GetTurnPlayer()==tp or Duel.IsExistingMatchingCard(c72044448.cfilter2,tp,LOCATION_ONFIELD,0,1,nil))
end
-- 目标函数：检查并选择场上1张可除外的卡（排除本卡自身）作为对象，并登记除外操作信息。
function c72044448.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【确认真实脚本缺陷 / YGO304】对象转移校验 if chkc then 仅检查 chkc:IsOnField() and chkc:IsAbleToRemove()，缺少自身排除（chkc~=e:GetHandler()），与同函数 Duel.IsExistingTarget / Duel.SelectTarget 排除 e:GetHandler() 不一致。影响：在暗迁士等转移对象效果处理时，可能将对象非法转移到本卡自身。正确思路：补充 and chkc~=e:GetHandler() 条件。
	if chkc then return chkc:IsOnField() and chkc:IsAbleToRemove() end
	-- 发动条件检查：确认双方场上存在至少1张除本卡自身外可除外的卡。
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 向操作玩家发送选择要除外的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让操作玩家从双方场上选择1张除本卡自身外可除外的卡作为对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,e:GetHandler())
	-- 登记操作信息：预计除外所选的1张对象卡。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- 效果处理函数：若对象卡仍与效果保持联系，则将其表侧除外。
function c72044448.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次发动时选择的对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 执行除外操作，将对象卡以表侧表示从游戏中除外。
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
