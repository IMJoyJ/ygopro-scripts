--インフェルノクインデーモン
-- 效果：
-- 这张卡的控制者在自己的每1个准备阶段支付500基本分。当这张卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出2或5，则使此效果无效并将其破坏。只要这张卡在场上存在，在每1个回合的准备阶段指定自己场上1只名称中含有「恶魔」字样的怪兽，被指定的怪兽到结束阶段为止，攻击力上升1000点。
function c8581705.initial_effect(c)
	-- 这张卡的控制者在自己的每1个准备阶段支付500基本分。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c8581705.mtcon)
	e1:SetOperation(c8581705.mtop)
	c:RegisterEffect(e1)
	-- 当这张卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出2或5，则使此效果无效并将其破坏。（注意第16行与第49行存在诊断问题）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	-- 【真实缺陷/YGO402】不入连锁的 EFFECT_TYPE_CONTINUOUS 效果 e2 调用了 SetCategory(CATEGORY_DICE)。SetCategory 仅用于入连锁效果，此处多余且无效，建议移除。
	e2:SetCategory(CATEGORY_DICE)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetOperation(c8581705.disop)
	c:RegisterEffect(e2)
	-- 只要这张卡在场上存在，在每1个回合的准备阶段指定自己场上1只名称中含有「恶魔」字样的怪兽，被指定的怪兽到结束阶段为止，攻击力上升1000点。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(8581705,0))  --"攻击上升"
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTarget(c8581705.atktg)
	e3:SetOperation(c8581705.atkop)
	c:RegisterEffect(e3)
end
-- ①维持代价的条件函数：仅在自己的准备阶段触发
function c8581705.mtcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为效果控制者 tp
	return Duel.GetTurnPlayer()==tp
end
-- ①维持代价的处理函数：若能支付500基本分或受「万魔殿-恶魔的巢窟-」影响则选择不支付或支付500基本分，否则自毁
function c8581705.mtop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查玩家是否能支付500基本分，或处于「万魔殿-恶魔的巢窟-」（94585852）的效果适用下
	if Duel.CheckLPCost(tp,500) or Duel.IsPlayerAffectedByEffect(tp,94585852) then
		-- 检查玩家是否不受「万魔殿-恶魔的巢窟-」效果影响
		if not Duel.IsPlayerAffectedByEffect(tp,94585852)
			-- 或询问玩家是否使用「万魔殿-恶魔的巢窟-」的效果免除支付基本分
			or not Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(94585852,1)) then  --"是否使用「万魔殿-恶魔的巢窟-」的效果不支付基本分？"
			-- 让玩家支付500基本分作为维持代价
			Duel.PayLPCost(tp,500)
		end
	else
		-- 无法支付基本分且无免除效果时，以代价原因（REASON_COST）破坏自身
		Duel.Destroy(e:GetHandler(),REASON_COST)
	end
end
-- ②永续无效效果的处理函数：当对方取对象效果处理时若对象包含自身则掷1次骰子，掷出2或5时无效该效果并破坏发动源（注意第49行缺少关联检查）
function c8581705.disop(e,tp,eg,ep,ev,re,r,rp)
	if ep==tp then return end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取第 ev 个连锁的所有对象卡组
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 【真实缺陷/YGO387】EVENT_CHAIN_SOLVING 永续无效效果仅检查了 `tg:IsContains(e:GetHandler())` 与 `Duel.IsChainDisablable(ev)`，缺少自身关联检查 `e:GetHandler():IsRelateToEffect(re)`。影响：若这张卡成为对象后离场再回场（或盖放失联），虽然与 re 已无关联，但仍会误触发掷骰子无效并破坏对方卡（见 #2577）。正确写法：增加 `or not e:GetHandler():IsRelateToEffect(re)`。
	if not tg or not tg:IsContains(e:GetHandler()) or not Duel.IsChainDisablable(ev) then return false end
	local rc=re:GetHandler()
	-- 控制者掷1次骰子，获取点数 dc（1-6）
	local dc=Duel.TossDice(tp,1)
	if dc~=2 and dc~=5 then return end
	-- 尝试无效第 ev 个连锁的效果（强制参数 true），若成功且发动源卡 rc 仍与其效果关联
	if Duel.NegateEffect(ev,true) and rc:IsRelateToEffect(re) then
		-- 以效果原因破坏对方发动源卡 rc
		Duel.Destroy(rc,REASON_EFFECT)
	end
end
-- ③效果的对象过滤函数：检查是否为表侧表示且卡名含有「恶魔」（0x45）字段的怪兽
function c8581705.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x45)
end
-- ③效果的发动检测与取对象函数：强制发动，提示并选择双方场上1只表侧「恶魔」怪兽作为对象
function c8581705.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c8581705.filter(chkc) end
	if chk==0 then return true end
	-- 向自己玩家发送提示消息：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从双方场上选择1只满足 c8581705.filter 的表侧「恶魔」怪兽并设为对象
	Duel.SelectTarget(tp,c8581705.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- ③效果的处理函数：若对象卡仍表侧在场且与效果关联，则赋予其直到回合结束攻击力上升1000点的单卡永续效果
function c8581705.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的第1个对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 被指定的怪兽到结束阶段为止，攻击力上升1000点。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(1000)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
