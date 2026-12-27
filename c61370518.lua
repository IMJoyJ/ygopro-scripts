--迅雷の魔王－スカル・デーモン
-- 效果：
-- 这张卡的控制者在自己的每1个准备阶段支付500基本分。当这张卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出1·3·6，则使此效果无效并将其破坏。
function c61370518.initial_effect(c)
	-- 这张卡的控制者在自己的每1个准备阶段支付500基本分。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c61370518.mtcon)
	e1:SetOperation(c61370518.mtop)
	c:RegisterEffect(e1)
	-- 当这张卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出1·3·6，则使此效果无效并将其破坏。
	local e2=Effect.CreateEffect(c)
	-- 静态分析诊断（YGO402，Info）：冗余写法。e2 为不入连锁的 EFFECT_TYPE_CONTINUOUS 效果，SetCategory 仅用于入连锁的发动型效果，引擎不会读取此处的 CATEGORY_DICE，可删去。
	e2:SetCategory(CATEGORY_DICE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetOperation(c61370518.disop)
	c:RegisterEffect(e2)
end
-- 准备阶段维持代价效果的发动条件判断函数。
function c61370518.mtcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前是否为这张卡控制者（tp）自己的回合。
	return Duel.GetTurnPlayer()==tp
end
-- 准备阶段维持代价的处理函数：支付500基本分，若有「万魔殿-恶魔的巢窟-」适用则可选择不支付；若无法支付则破坏这张卡。
function c61370518.mtop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查控制者能否支付500基本分，或者是否受到「万魔殿-恶魔的巢窟-」（94585852）的效果影响。
	if Duel.CheckLPCost(tp,500) or Duel.IsPlayerAffectedByEffect(tp,94585852) then
		-- 判断是否没有受到「万魔殿-恶魔的巢窟-」的效果影响。
		if not Duel.IsPlayerAffectedByEffect(tp,94585852)
			-- 若受到「万魔殿-恶魔的巢窟-」影响，询问玩家是否适用其效果免除支付500基本分。
			or not Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(94585852,1)) then  --"是否使用「万魔殿-恶魔的巢窟-」的效果不支付基本分？"
			-- 让控制者支付500基本分。
			Duel.PayLPCost(tp,500)
		end
	else
		-- 无法支付500基本分且无「万魔殿-恶魔的巢窟-」保护时，作为代价破坏这张卡。
		Duel.Destroy(e:GetHandler(),REASON_COST)
	end
end
-- 效果处理时触发的骰子无效效果处理函数：检查是否以自身为对方取对象效果的对象，若是则掷骰并在掷出1·3·6时无效该效果并破坏对应卡片。
function c61370518.disop(e,tp,eg,ep,ev,re,r,rp)
	if ep==tp then return end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取当前正在处理的连锁（ev）所指定的对象卡片组。
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 检查对象组是否存在且包含这张卡，以及该连锁是否可以被无效。【脚本缺陷（YGO387）】此处缺少 not e:GetHandler():IsRelateToEffect(re) 关联检查：若本卡成为对方效果对象后在效果处理前曾离场再回场或变里侧再翻回表侧，tg:IsContains(e:GetHandler()) 仍可能返回 true，导致失联后的本卡仍错误掷骰并尝试无效对方连锁；应补上关联检查。
	if not tg or not tg:IsContains(e:GetHandler()) or not Duel.IsChainDisablable(ev) then return false end
	local rc=re:GetHandler()
	-- 由这张卡控制者（tp）掷1次骰子。
	local dc=Duel.TossDice(tp,1)
	if dc==1 or dc==3 or dc==6 then
		-- 若掷出1、3、6，则尝试强制使连锁 ev 的效果无效（NegateEffect(ev,true)），并检查对方发动效果的卡是否仍与该效果相关联。
		if Duel.NegateEffect(ev,true) and rc:IsRelateToEffect(re) then
			-- 将无效化的那张对方效果来源卡片破坏。
			Duel.Destroy(rc,REASON_EFFECT)
		end
	end
end
