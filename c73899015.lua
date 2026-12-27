--ヴェノム・スネーク
-- 效果：
-- 1回合只有1次，可以给对方场上1只怪兽放置1个毒指示物。这个效果使用的回合这只怪兽不能攻击宣言。
function c73899015.initial_effect(c)
	-- 1回合只有1次，可以给对方场上1只怪兽放置1个毒指示物。这个效果使用的回合这只怪兽不能攻击宣言。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(73899015,0))  --"放置指示物"
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c73899015.cost)
	e1:SetTarget(c73899015.target)
	e1:SetOperation(c73899015.operation)
	c:RegisterEffect(e1)
end
c73899015.mentioned_counter={
	[0x1009]=true,
}
-- 发动代价函数：检查本卡本回合尚未攻击宣言，并给本卡注册本回合不能攻击宣言的誓约限制效果。
function c73899015.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetAttackAnnouncedCount()==0 end
	-- 这个效果使用的回合这只怪兽不能攻击宣言。创建一个不可无效的誓约效果并注册到自身，持续至回合结束。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e:GetHandler():RegisterEffect(e1)
end
-- 目标函数：检查对象转移合法性（存在漏判位置的缺陷），选择对方怪兽区1只可放置毒指示物的怪兽并登记指示物操作信息。
function c73899015.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [缺陷 YGO304] 对象转移校验 `if chkc then` 仅校验了控制者为1-tp与可放置毒指示物，缺少 `chkc:IsLocation(LOCATION_MZONE)` 位置限定，与同函数 `Duel.IsExistingTarget`/`SelectTarget` 限定的对方怪兽区不一致；若对方魔陷区等其他区域存在可接受毒指示物的卡，暗迁士等转移对象效果可能将其非法转移至非怪兽区卡。正确思路：补充 `chkc:IsLocation(LOCATION_MZONE)`。
	if chkc then return chkc:IsControler(1-tp) and chkc:IsCanAddCounter(0x1009,1) end
	-- 发动条件检查：对方怪兽区至少存在1只可以放置1个毒指示物的怪兽。
	if chk==0 then return Duel.IsExistingTarget(Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,nil,0x1009,1) end
	-- 向发动玩家发送选择对方怪兽的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPPO)  --"请选择对方的卡"
	-- 让发动玩家从对方怪兽区选择1只可放置毒指示物的怪兽作为目标对象。
	local g=Duel.SelectTarget(tp,Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,1,nil,0x1009,1)
	-- 登记本次连锁的指示物操作信息（预计放置1个）。
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0)
end
-- 效果处理函数：若目标仍相关且可放置毒指示物，则记录其攻击力并放置1个毒指示物；若攻击力因此降为0则触发蛇毒沼泽专用自定义事件。
function c73899015.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的目标怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsCanAddCounter(0x1009,1) then
		local atk=tc:GetAttack()
		tc:AddCounter(0x1009,1)
		if atk>0 and tc:IsAttack(0) then
			-- 当目标怪兽的攻击力因放置毒指示物而从大于0变成0时，触发「蛇毒沼泽」（54306223）用的自定义事件以进行破坏处理。
			Duel.RaiseEvent(tc,EVENT_CUSTOM+54306223,e,0,0,0,0)
		end
	end
end
