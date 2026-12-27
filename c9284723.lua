--ヴェノム・ボア
-- 效果：
-- 1回合只有1次，可以给对方场上1只怪兽放置2个毒指示物。这个效果使用的回合这只怪兽不能攻击宣言。
function c9284723.initial_effect(c)
	-- 1回合只有1次，可以给对方场上1只怪兽放置2个毒指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(9284723,0))  --"放置指示物"
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c9284723.cost)
	e1:SetTarget(c9284723.target)
	e1:SetOperation(c9284723.operation)
	c:RegisterEffect(e1)
end
c9284723.mentioned_counter={
	[0x1009]=true,
}
-- 定义效果的代价：检查本卡本回合尚未攻击宣言，并施加直到回合结束不能攻击宣言的誓约限制
function c9284723.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetAttackAnnouncedCount()==0 end
	-- 这个效果使用的回合这只怪兽不能攻击宣言。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e:GetHandler():RegisterEffect(e1)
end
-- 定义效果的对象与操作信息：检查并选择对方场上1只可放置2个毒指示物的怪兽作为对象（【缺陷】chkc 分支缺少位置限定，见 id 5）
function c9284723.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】真实缺陷：对象转移校验分支 `if chkc then` 仅检查了 `chkc:IsControler(1-tp)` 和 `chkc:IsCanAddCounter(0x1009,2)`，缺少 `chkc:IsLocation(LOCATION_MZONE)`；ocgcore 的 `card::is_can_add_counter` 在未传 `loc` 时仅限定卡片在 `LOCATION_ONFIELD`（全场表侧），且毒指示物（0x1009）带有 `COUNTER_WITHOUT_PERMIT`，导致面对转对象效果（如暗迁士等）时目标可能被非法转移到对方魔法与陷阱区域的表侧卡上，与卡文“对方场上1只怪兽”不符。正确写法应改为 `if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsCanAddCounter(0x1009,2) end`。
	if chkc then return chkc:IsControler(1-tp) and chkc:IsCanAddCounter(0x1009,2) end
	-- 检查对方怪兽区域是否存在至少1只可以放置2个毒指示物（0x1009）的怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,nil,0x1009,2) end
	-- 向操作玩家 tp 发送选择表侧表示的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从对方怪兽区域选取1只可放置2个毒指示物的怪兽设为本效果对象
	local g=Duel.SelectTarget(tp,Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,1,nil,0x1009,2)
	-- 登记放置2个指示物（CATEGORY_COUNTER）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,2,0,0)
end
-- 定义效果的处理：若对象仍与效果关联且可放置2个毒指示物则执行放置，若其攻击力因此从大于0降为0则触发毒蛇沼泽自定义事件
function c9284723.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsCanAddCounter(0x1009,2) then
		local atk=tc:GetAttack()
		tc:AddCounter(0x1009,2)
		if atk>0 and tc:IsAttack(0) then
			-- 当对象怪兽因放置毒指示物使攻击力从大于0变为0时，触发自定义事件 EVENT_CUSTOM+54306223（供「毒蛇沼泽」破坏判定等联动使用）
			Duel.RaiseEvent(tc,EVENT_CUSTOM+54306223,e,0,0,0,0)
		end
	end
end
