--ヘルポーンデーモン
-- 效果：
-- 这张卡的控制者在自己的每1个准备阶段支付500基本分。当这张卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出3，则使此效果无效并将其破坏。只要这张卡在场上存在，除这张卡的同名卡以外，对方不能攻击自己场上名称中含有「恶魔」字样的怪兽。
function c73219648.initial_effect(c)
	-- 这张卡的控制者在自己的每1个准备阶段支付500基本分。（无法支付时因维持代价不足而破坏自身。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c73219648.mtcon)
	e1:SetOperation(c73219648.mtop)
	c:RegisterEffect(e1)
	-- 当这张卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出3，则使此效果无效并将其破坏。
	local e2=Effect.CreateEffect(c)
	-- 【冗余/YGO402(Info)】：e2为不入连锁的EFFECT_TYPE_CONTINUOUS效果，SetCategory仅用于入连锁的发动型效果，此处设置CATEGORY_DICE属于冗余写法（不影响实际掷骰处理，建议移除）。
	e2:SetCategory(CATEGORY_DICE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetOperation(c73219648.disop)
	c:RegisterEffect(e2)
	-- 只要这张卡在场上存在，除这张卡的同名卡以外，对方不能攻击自己场上名称中含有「恶魔」字样的怪兽。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(0,LOCATION_MZONE)
	e3:SetValue(c73219648.atktg)
	c:RegisterEffect(e3)
end
-- 准备阶段维持代价的触发条件：仅在自己的回合触发。
function c73219648.mtcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为这张卡的控制者。
	return Duel.GetTurnPlayer()==tp
end
-- 准备阶段维持代价的处理函数：优先判断是否受「万魔殿-恶魔的巢窟-」影响可免支付，否则支付500基本分；无法支付则破坏自身。
function c73219648.mtop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己是否能支付500基本分，或处于「万魔殿-恶魔的巢窟-」（94585852）的效果适用中。
	if Duel.CheckLPCost(tp,500) or Duel.IsPlayerAffectedByEffect(tp,94585852) then
		-- 检查自己是否不受「万魔殿-恶魔的巢窟-」效果影响。
		if not Duel.IsPlayerAffectedByEffect(tp,94585852)
			-- 若适用「万魔殿-恶魔的巢窟-」，询问玩家是否选择使用其效果免除支付500基本分。
			or not Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(94585852,1)) then  --"是否使用「万魔殿-恶魔的巢窟-」的效果不支付基本分？"
			-- 让自己支付500点基本分作为维持代价。
			Duel.PayLPCost(tp,500)
		end
	else
		-- 无法支付500点基本分时，以代价原因（REASON_COST）破坏这张卡。
		Duel.Destroy(e:GetHandler(),REASON_COST)
	end
end
-- 取自身为对象的对方效果处理时掷骰无效并破坏的永续处理函数。【真实缺陷/YGO387】：缺少e:GetHandler():IsRelateToEffect(re)关联检查（见第46行说明）。
function c73219648.disop(e,tp,eg,ep,ev,re,r,rp)
	if ep==tp then return end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取当前正在处理的连锁效果（ev）所指定的所有对象卡。
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 检查对象是否包含自身且该连锁可被无效。【真实缺陷/YGO387】：缺少e:GetHandler():IsRelateToEffect(re)检查，若这张卡被对方取对象后离场再回场或盖放再翻开而失联，tg:IsContains(e:GetHandler())仍为true，仍会错误掷骰并无效破坏对方卡片（ygopro-scripts #2577同类缺陷），应补上not e:GetHandler():IsRelateToEffect(re)。
	if not tg or not tg:IsContains(e:GetHandler()) or not Duel.IsChainDisablable(ev) then return false end
	local rc=re:GetHandler()
	-- 让控制者掷1次骰子。
	local dc=Duel.TossDice(tp,1)
	if dc~=3 then return end
	-- 若骰子结果为3，则使该连锁效果无效，并确认发动源卡仍与该效果相关联。
	if Duel.NegateEffect(ev,true) and rc:IsRelateToEffect(re) then
		-- 将发动该被无效效果的对方卡片以效果原因破坏。
		Duel.Destroy(rc,REASON_EFFECT)
	end
end
-- 攻击对象限制条件：除「地狱兵卒恶魔」（73219648）同名卡以外，自己场上表侧表示的「恶魔」怪兽（字段0x45）不能被选为攻击对象。
function c73219648.atktg(e,c)
	return c:IsFaceup() and c:IsSetCard(0x45) and not c:IsCode(73219648)
end
