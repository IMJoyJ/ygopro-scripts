--フィッシュアンドキックス
-- 效果：
-- 从游戏中除外的自己的鱼族·海龙族·水族怪兽有3只以上的场合，选择场上存在的1张卡发动。选择的卡从游戏中除外。
function c32703716.initial_effect(c)
	-- 从游戏中除外的自己的鱼族·海龙族·水族怪兽有3只以上的场合，选择场上存在的1张卡发动。选择的卡从游戏中除外。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c32703716.condition)
	e1:SetTarget(c32703716.target)
	e1:SetOperation(c32703716.activate)
	c:RegisterEffect(e1)
end
-- 筛选表侧表示的鱼族·海龙族·水族怪兽（用于统计除外区的数量）
function c32703716.cfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_FISH+RACE_SEASERPENT+RACE_AQUA)
end
-- 发动条件函数：检查自己除外区是否存在至少3只表侧表示的鱼族·海龙族·水族怪兽
function c32703716.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己除外区（LOCATION_REMOVED）中满足cfilter的怪兽是否有3只以上
	return Duel.IsExistingMatchingCard(c32703716.cfilter,tp,LOCATION_REMOVED,0,3,nil)
end
-- 效果的目标校验与选择函数（脚本缺陷/YGO304：if chkc分支遗漏排除本卡自身，见id=6）
function c32703716.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验`if chkc then`未排除本卡自身（缺少chkc~=e:GetHandler()），与同函数Duel.IsExistingTarget/Duel.SelectTarget均传入e:GetHandler()排除自身不一致；当暗迁士等转移对象的效果适用时，可能非法将对象转移至发动中的通常魔法「鱼和踢出」自身；正确写法应改为`if chkc then return chkc:IsOnField() and chkc:IsAbleToRemove() and chkc~=e:GetHandler() end`
	if chkc then return chkc:IsOnField() and chkc:IsAbleToRemove() end
	-- 检查双方场上（除本卡自身外）是否存在至少1张可成为对象且可被除外的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 向自己弹出提示「请选择要除外的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让自己在双方场上（排除本卡自身）选择1张可被除外的卡作为效果对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,e:GetHandler())
	-- 设置操作信息：预计将选中的1张对象卡除外（CATEGORY_REMOVE）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- 效果处理函数：若对象卡仍与本效果关联，则将其表侧表示除外
function c32703716.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第1张对象卡tc
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 将对象卡tc以表侧表示（POS_FACEUP）从游戏中以效果（REASON_EFFECT）除外
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
