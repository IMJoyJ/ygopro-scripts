--ダークビショップデーモン
-- 效果：
-- 这张卡的控制者在自己的每1个准备阶段支付500基本分。当自己场上存在的名称中含有「恶魔」字样的怪兽卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出1·3·6，则使此效果无效并将其破坏。
function c35798491.initial_effect(c)
	-- 这张卡的控制者在自己的每1个准备阶段支付500基本分。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c35798491.mtcon)
	e1:SetOperation(c35798491.mtop)
	c:RegisterEffect(e1)
	-- 当自己场上存在的名称中含有「恶魔」字样的怪兽卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出1·3·6，则使此效果无效并将其破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	-- （静态诊断核实：YGO402 Info 提示属实，但不构成功能缺陷。）e2 为不入连锁的 EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS 效果，SetCategory 仅用于入连锁的发动型效果，此处设置 CATEGORY_DICE 属于冗余元数据，不会影响实际处理，为保持脚本整洁可移除。
	e2:SetCategory(CATEGORY_DICE)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetOperation(c35798491.disop)
	c:RegisterEffect(e2)
end
-- 维持代价条件函数：限定在自己的准备阶段触发
function c35798491.mtcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为自己
	return Duel.GetTurnPlayer()==tp
end
-- 维持代价处理函数：若能支付500基本分或受到「万魔殿-恶魔的巢窟-」影响，则询问是否免付，否则支付500基本分；若无法支付则因代价不足而破坏自身
function c35798491.mtop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己是否能支付500基本分，或者是否正受到「万魔殿-恶魔的巢窟-」(94585852)的效果影响
	if Duel.CheckLPCost(tp,500) or Duel.IsPlayerAffectedByEffect(tp,94585852) then
		-- 若未受到「万魔殿-恶魔的巢窟-」的效果影响，则直接走支付基本分的分支
		if not Duel.IsPlayerAffectedByEffect(tp,94585852)
			-- 若受「万魔殿-恶魔的巢窟-」影响，询问玩家是否使用其效果不支付基本分
			or not Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(94585852,1)) then  --"是否使用「万魔殿-恶魔的巢窟-」的效果不支付基本分？"
			-- 让控制者支付500基本分作为维持代价
			Duel.PayLPCost(tp,500)
		end
	else
		-- 无法支付500基本分且无免付效果时，将这张卡以代价原因破坏
		Duel.Destroy(e:GetHandler(),REASON_COST)
	end
end
-- 过滤函数：筛选自己场上表侧表示且卡名含有「恶魔」(0x45)的怪兽
function c35798491.filter(c,tp)
	return c:IsLocation(LOCATION_MZONE) and c:IsControler(tp) and c:IsFaceup() and c:IsSetCard(0x45)
end
-- 连锁处理时效果函数：当对方发动的取对象效果以自己场上表侧表示「恶魔」怪兽为对象且可被无效时，掷1次骰子，掷出1·3·6则无效该效果并尝试破坏其发动卡
function c35798491.disop(e,tp,eg,ep,ev,re,r,rp)
	if ep==tp then return end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取当前正在处理的连锁(ev)的所有对象卡片组
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 检查对象组是否存在己方场上表侧表示「恶魔」怪兽，以及该连锁效果是否可以被无效，否则中止处理
	if not tg or not tg:IsExists(c35798491.filter,1,nil,tp) or not Duel.IsChainDisablable(ev) then return false end
	local rc=re:GetHandler()
	-- 让控制者掷1次骰子并将点数存入dc
	local dc=Duel.TossDice(tp,1)
	if dc==1 or dc==3 or dc==6 then
		-- 若使连锁ev的效果无效成功（第2参数为true）且发动源卡片rc仍与该效果关联
		if Duel.NegateEffect(ev,true) and rc:IsRelateToEffect(re) then
			-- 将对方发动该效果的卡片rc以效果原因破坏
			Duel.Destroy(rc,REASON_EFFECT)
		end
	end
end
