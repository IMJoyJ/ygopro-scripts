--本陣強襲
-- 效果：
-- 选择自己场上存在的1只怪兽发动。选择的卡破坏，之后，对方卡组最上面的2张卡送去墓地。
function c62633180.initial_effect(c)
	-- 选择自己场上存在的1只怪兽发动。选择的卡破坏，之后，对方卡组最上面的2张卡送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c62633180.target)
	e1:SetOperation(c62633180.activate)
	c:RegisterEffect(e1)
end
-- 目标与对象检查函数：选择自己场上1只怪兽作为破坏对象（注意：if chk==0 then缺少Duel.IsPlayerCanDiscardDeck(1-tp,2)检查，详见第20行说明）
function c62633180.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) end
	-- 发动前仅检查自己场上是否存在1只可作为对象的怪兽；【缺陷/YGO360】缺失Duel.IsPlayerCanDiscardDeck(1-tp,2)判定，按官方FAQ（cid=6282），对方卡组为1张以下时不能发动本卡，当前写法会导致非法空发
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示玩家选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从自己场上选择1只怪兽作为发动对象
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置操作信息：预计将选中的对象怪兽破坏
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 设置操作信息：预计将对方卡组最上面2张卡送去墓地；【缺陷/YGO360】本卡为非必发效果且顶层无条件声明CATEGORY_DECKDES并在Operation执行Duel.DiscardDeck，但target的chk==0缺少Duel.IsPlayerCanDiscardDeck(1-tp,2)校验，违反官方裁定（对方卡组1张以下时不可发动），应在chk==0中补上and Duel.IsPlayerCanDiscardDeck(1-tp,2)
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,1-tp,2)
end
-- 效果处理函数：若对象怪兽仍在场上并与效果相关联则破坏之，成功破坏后将对方卡组最上面2张卡送去墓地
function c62633180.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认对象怪兽与当前效果有关联，并尝试用效果将其破坏
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)>0 then
		-- 中断当前效果处理，使破坏与之后的卡组顶送墓视为不同时处理
		Duel.BreakEffect()
		-- 将对方卡组最上面的2张卡因效果送去墓地
		Duel.DiscardDeck(1-tp,2,REASON_EFFECT)
	end
end
