--次元合成師
-- 效果：
-- ①：1回合1次，自己主要阶段才能发动。自己卡组最上面的卡除外，这张卡的攻击力直到回合结束时上升500。
-- ②：自己场上的这张卡被破坏送去墓地时，以除外的1只自己怪兽为对象才能发动。那只怪兽加入手卡。
function c36733451.initial_effect(c)
	-- ①：1回合1次，自己主要阶段才能发动。自己卡组最上面的卡除外，这张卡的攻击力直到回合结束时上升500。【真实缺陷】第8行 SetCategory 仅写了 CATEGORY_ATKCHANGE，遗漏了 CATEGORY_REMOVE；且第45行 SetReset 遗漏了 RESET_DISABLE，详见对应诊断行注释。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(36733451,0))  --"攻击上升"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c36733451.target)
	e1:SetOperation(c36733451.operation)
	c:RegisterEffect(e1)
	-- ②：自己场上的这张卡被破坏送去墓地时，以除外的1只自己怪兽为对象才能发动。那只怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(36733451,1))  --"选择除外的1张自己怪兽卡加入手牌"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c36733451.thcon)
	e2:SetTarget(c36733451.thtg)
	e2:SetOperation(c36733451.thop)
	c:RegisterEffect(e2)
end
-- 检查发动玩家卡组最上方是否存在可被除外的卡，并登记除外操作信息
function c36733451.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取发动玩家卡组最上方的1张卡作为卡片组
		local g=Duel.GetDecktopGroup(tp,1)
		local tc=g:GetFirst()
		return tc and tc:IsAbleToRemove()
	end
	-- 登记当前连锁的除外操作信息（预计将自己卡组的1张卡除外）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
end
-- 效果①的处理函数：确认卡组顶仍有可除外卡后，禁用洗卡检测并将其表侧除外，随后自身攻击力直到回合结束时上升500（注：第8行漏写 CATEGORY_REMOVE、第45行漏写 RESET_DISABLE）
function c36733451.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动玩家卡组最上方的1张卡作为卡片组
	local g=Duel.GetDecktopGroup(tp,1)
	local tc=g:GetFirst()
	if not tc or not tc:IsAbleToRemove() then return end
	-- 关闭紧接着的除外操作后的自动洗卡检测，确保只从卡组顶直接除外而不洗切卡组
	Duel.DisableShuffleCheck()
	-- 将自己卡组最上方的1张卡表侧除外。【真实缺陷 / YGO402】发动型效果 e1 在 target 中登记了 CATEGORY_REMOVE 且在此调用了 Duel.Remove，但第8行 e1:SetCategory(CATEGORY_ATKCHANGE) 未包含 CATEGORY_REMOVE，会导致依赖效果分类检测的效果或 AI/工具漏判其包含除外处理；应改为 e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_REMOVE)。
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这张卡的攻击力直到回合结束时上升500。（注：第45行缺少 RESET_DISABLE，详见诊断行注释）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		-- 【真实缺陷 / YGO401 / 官方FAQ 18191】仅作用于自身的怪兽攻守变化效果（EFFECT_TYPE_SINGLE 且 owner==handler）在 SetReset 中缺少 RESET_DISABLE；按 ocgcore card.cpp:1767 及官方 FAQ 18191，被无限泡影/效果遮蒙者等临时无效时本应永久解除该攻击力上升效果，缺少 RESET_DISABLE 会导致无效时未重置（临时无效结束后错误回弹）。应改为 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(500)
		c:RegisterEffect(e1)
	end
end
-- 效果②的发动条件：自身因破坏送去墓地，且送墓前位置在场上、前控制者为发动玩家
function c36733451.thcon(e,tp,eg,ep,ev,re,r,rp)
	return bit.band(r,REASON_DESTROY)>0
		and e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
		and e:GetHandler():IsPreviousControler(tp)
end
-- 过滤条件：表侧除外（里侧除外不可选，符合官方裁定）、属于怪兽且可加入手卡的卡
function c36733451.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 检查并选择效果②的对象（自己除外区1只表侧表示怪兽），并登记加入手卡的操作信息
function c36733451.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_REMOVED) and c36733451.filter(chkc) end
	-- 检查自己除外区是否存在至少1只满足过滤条件且可成为效果对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(c36733451.filter,tp,LOCATION_REMOVED,0,1,nil) end
	-- 向发动玩家发送选择要加入手卡的卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动玩家从自己除外区选择1只表侧表示怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c36733451.filter,tp,LOCATION_REMOVED,0,1,1,nil)
	-- 登记当前连锁的加入手卡操作信息（目标为所选的除外怪兽）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,g:GetCount(),0,0)
end
-- 效果②的处理函数：若对象仍与本效果有联系，则将其加入手卡并给对方确认
function c36733451.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁中指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 将作为对象的除外怪兽加入其持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 向对方玩家公开确认刚刚加入手卡的卡片
		Duel.ConfirmCards(1-tp,tc)
	end
end
