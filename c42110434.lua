--ナチュル・バタフライ
-- 效果：
-- 1回合1次，对方怪兽的攻击宣言时才能发动。把自己卡组最上面1张卡送去墓地，那次攻击无效。
function c42110434.initial_effect(c)
	-- 1回合1次，对方怪兽的攻击宣言时才能发动。把自己卡组最上面1张卡送去墓地，那次攻击无效。（注：【脚本缺陷 YGO316】效果 e1 未调用 e1:SetCategory(CATEGORY_DECKDES)，下方 target 却顶层无条件声明了 CATEGORY_DECKDES，缺失分类设置会导致依赖 IsHasCategory 的检测或提示异常。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(42110434,0))  --"攻击无效"
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c42110434.condition)
	e1:SetTarget(c42110434.target)
	e1:SetOperation(c42110434.operation)
	c:RegisterEffect(e1)
end
-- 发动条件函数：判断发起攻击宣言的怪兽控制者是否为对方
function c42110434.condition(e,tp,eg,ep,ev,re,r,rp)
	return eg:GetFirst():GetControler()~=tp
end
-- 发动检测与信息登记函数：检查玩家是否可以将卡组最上面1张卡送去墓地并登记操作信息
function c42110434.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否可以把卡组最上面1张卡送去墓地
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1) end
	-- 【脚本缺陷 YGO316】顶层无条件声明了 CATEGORY_DECKDES 操作信息，但效果 e1 完全省略了 SetCategory(CATEGORY_DECKDES)，导致检测效果分类时无法识别该效果包含从卡组送墓处理。应在 initial_effect 中补充 e1:SetCategory(CATEGORY_DECKDES)。
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,1)
end
-- 效果处理函数：把自己卡组最上面1张卡送去墓地，然后无效那次攻击
function c42110434.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果原因把自己卡组最上面1张卡送去墓地
	Duel.DiscardDeck(tp,1,REASON_EFFECT)
	-- 使这次攻击无效
	Duel.NegateAttack()
end
