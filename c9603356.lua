--シャドウナイトデーモン
-- 效果：
-- 这张卡的控制者在自己的每1个准备阶段支付900基本分。当这张卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出3，则使此效果无效并将其破坏。这张卡对对方玩家造成的战斗伤害减半。
function c9603356.initial_effect(c)
	-- 这张卡的控制者在自己的每1个准备阶段支付900基本分。（注：含「万魔殿-恶魔的巢窟-」94585852 替代免付处理及无法支付时自毁的维护代价逻辑。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c9603356.mtcon)
	e1:SetOperation(c9603356.mtop)
	c:RegisterEffect(e1)
	-- 当这张卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出3，则使此效果无效并将其破坏。（注：第16行存在 YGO402 冗余设置，第44行存在 YGO387 缺少 IsRelateToEffect(re) 的真缺陷。）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	-- 【YGO402 冗余/非必要设置】e2 为不入连锁的 EFFECT_TYPE_CONTINUOUS 效果，SetCategory(CATEGORY_DICE) 仅用于入连锁效果的分类判定（如星尘龙等发动条件检测），在此处无实际规则意义，属冗余设置（虽无害但应移除）。
	e2:SetCategory(CATEGORY_DICE)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetOperation(c9603356.disop)
	c:RegisterEffect(e2)
	-- 这张卡对对方玩家造成的战斗伤害减半。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
	-- 通过 aux.ChangeBattleDamage(1,HALF_DAMAGE) 将这张卡对对方玩家（1）造成的战斗伤害修改为减半。
	e3:SetValue(aux.ChangeBattleDamage(1,HALF_DAMAGE))
	c:RegisterEffect(e3)
end
-- 准备阶段维护代价的触发条件函数：仅在自己的准备阶段（当前回合玩家等于控制者）触发。
function c9603356.mtcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否等于本卡的控制者 tp。
	return Duel.GetTurnPlayer()==tp
end
-- 准备阶段维护代价的处理函数：若能支付900基本分或受「万魔殿-恶魔的巢窟-」影响，则询问是否免付否则支付900基本分；若无法支付基本分则将自身破坏。
function c9603356.mtop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查控制者 tp 是否能够支付900基本分，或者是否处于「万魔殿-恶魔的巢窟-」（94585852）的免付效果影响下。
	if Duel.CheckLPCost(tp,900) or Duel.IsPlayerAffectedByEffect(tp,94585852) then
		-- 判断是否未受到「万魔殿-恶魔的巢窟-」（94585852）的效果影响。
		if not Duel.IsPlayerAffectedByEffect(tp,94585852)
			-- 若受「万魔殿-恶魔的巢窟-」影响，则询问控制者是否使用其效果不支付这900基本分；选择“否”时仍需支付。
			or not Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(94585852,1)) then  --"是否使用「万魔殿-恶魔的巢窟-」的效果不支付基本分？"
			-- 控制者 tp 支付900点基本分作为维持代价。
			Duel.PayLPCost(tp,900)
		end
	else
		-- 若无法支付900基本分且无「万魔殿」免付保护，则以代价原因（REASON_COST）破坏这张卡自身。
		Duel.Destroy(e:GetHandler(),REASON_COST)
	end
end
-- e2 的永续处理函数（在对方效果处理时触发）：检查是否由对方发动、是否为取对象效果且以自身为对象并可被无效，随后掷1次骰子，若掷出3则无效该效果并尝试破坏其发动源卡片。（注：第44行缺少 IsRelateToEffect(re) 缺陷。）
function c9603356.disop(e,tp,eg,ep,ev,re,r,rp)
	if ep==tp then return end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取当前正在处理的连锁 ev 的所有对象卡片组 tg。
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 检查对象组是否包含本卡且该连锁可被无效。【缺陷 YGO387】缺少自身关联检查 e:GetHandler():IsRelateToEffect(re)：若本卡成为对方效果对象后在效果处理前离场再回场或里侧盖放再翻开（已与 re 失联），tg:IsContains(e:GetHandler()) 仍会返回 true，导致错误地继续掷骰子并无效/破坏对方效果（对应 #2577 问题）。
	if not tg or not tg:IsContains(e:GetHandler()) or not Duel.IsChainDisablable(ev) then return false end
	local rc=re:GetHandler()
	-- 己方 tp 掷1次骰子并记录结果点数 dc。
	local dc=Duel.TossDice(tp,1)
	if dc~=3 then return end
	-- 若掷出3点，则调用 Duel.NegateEffect(ev,true) 使该连锁效果无效，并检查发动源卡片 rc 是否仍与效果 re 有联系。
	if Duel.NegateEffect(ev,true) and rc:IsRelateToEffect(re) then
		-- 当效果成功无效且发动源卡片 rc 仍与 re 保持联系时，以效果原因将 rc 破坏。
		Duel.Destroy(rc,REASON_EFFECT)
	end
end
