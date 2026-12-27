--デスルークデーモン
-- 效果：
-- 这张卡的控制者在自己的每1个准备阶段支付500基本分。当这张卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出3，则使此效果无效并将其破坏。当自己场上的「灭绝国王恶魔」被破坏送去墓地时，可以从手卡将这张卡送去墓地，将此「灭绝国王恶魔」特殊召唤上场。
function c72192100.initial_effect(c)
	-- 这张卡的控制者在自己的每1个准备阶段支付500基本分。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c72192100.mtcon)
	e1:SetOperation(c72192100.mtop)
	c:RegisterEffect(e1)
	-- 当这张卡成为对方所控制的卡的效果对象时，在效果处理时掷1次骰子，若掷出3，则使此效果无效并将其破坏。
	local e2=Effect.CreateEffect(c)
	-- 【诊断确认-轻度冗余/YGO402】e2为不入连锁的EFFECT_TYPE_CONTINUOUS效果，SetCategory仅用于入连锁效果，此处设置CATEGORY_DICE属于多余代码，无实际效果作用，建议移除。
	e2:SetCategory(CATEGORY_DICE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetOperation(c72192100.disop)
	c:RegisterEffect(e2)
	-- 当自己场上的「灭绝国王恶魔」被破坏送去墓地时，可以从手卡将这张卡送去墓地，将此「灭绝国王恶魔」特殊召唤上场。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetDescription(aux.Stringid(72192100,0))  --"特殊召唤"
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetRange(LOCATION_HAND)
	e3:SetCost(c72192100.spcost)
	e3:SetTarget(c72192100.sptg)
	e3:SetOperation(c72192100.spop)
	c:RegisterEffect(e3)
end
-- 准备阶段维持代价效果的发动条件函数。
function c72192100.mtcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为这张卡的控制者。
	return Duel.GetTurnPlayer()==tp
end
-- 准备阶段维持代价效果的处理函数：支付500基本分（或选择适用「万魔殿-恶魔的巢窟-」不支付），无法支付则破坏自身。
function c72192100.mtop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查控制者能否支付500基本分，或者是否正受到「万魔殿-恶魔的巢窟-」的效果影响。
	if Duel.CheckLPCost(tp,500) or Duel.IsPlayerAffectedByEffect(tp,94585852) then
		-- 如果控制者未受到「万魔殿-恶魔的巢窟-」的效果影响。
		if not Duel.IsPlayerAffectedByEffect(tp,94585852)
			-- 或者控制者选择不使用「万魔殿-恶魔的巢窟-」的效果来免除支付基本分。
			or not Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(94585852,1)) then  --"是否使用「万魔殿-恶魔的巢窟-」的效果不支付基本分？"
			-- 让控制者支付500基本分。
			Duel.PayLPCost(tp,500)
		end
	else
		-- 无法支付500基本分时，以代价原因破坏这张卡自身。
		Duel.Destroy(e:GetHandler(),REASON_COST)
	end
end
-- 效果处理时掷骰子无效并破坏的处理函数，监听对方取对象效果处理开始。【脚本缺陷/YGO387】第50行缺少e:GetHandler():IsRelateToEffect(re)关联检查。
function c72192100.disop(e,tp,eg,ep,ev,re,r,rp)
	if ep==tp then return end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取当前正在处理的连锁的对象卡片组。
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 【真实脚本缺陷/YGO387】检查对方连锁是否以自身为对象且可被无效，但缺少自身关联检查not e:GetHandler():IsRelateToEffect(re)。若自身成为对方取对象效果的对象后在连锁处理前离场再回场或里侧盖放失联，tg:IsContains(e:GetHandler())仍可能返回true，导致错误掷骰并误无效/破坏对方效果。应补上e:GetHandler():IsRelateToEffect(re)判断（见#2577）。
	if not tg or not tg:IsContains(e:GetHandler()) or not Duel.IsChainDisablable(ev) then return false end
	local rc=re:GetHandler()
	-- 控制者掷1次骰子。
	local dc=Duel.TossDice(tp,1)
	if dc~=3 then return end
	-- 如果成功使该连锁效果无效，且该效果的发动源卡仍与该效果有关联。
	if Duel.NegateEffect(ev,true) and rc:IsRelateToEffect(re) then
		-- 以效果原因破坏该连锁效果的发动源卡。
		Duel.Destroy(rc,REASON_EFFECT)
	end
end
-- 特殊召唤效果的发动代价函数。
function c72192100.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 以代价原因将手卡的这张卡送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 过滤满足条件的卡：卡名为「灭绝国王恶魔」、此前控制者为己方且此前位于场上、可成为此效果对象且可被此效果特殊召唤。
function c72192100.filter(c,e,tp)
	return c:IsCode(35975813) and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD)
		and c:IsCanBeEffectTarget(e) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 特殊召唤效果的目标选择与检查函数。
function c72192100.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return eg:IsContains(chkc) and c72192100.filter(chkc,e,tp) end
	-- 检查己方主要怪兽区是否有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and eg:IsExists(c72192100.filter,1,nil,e,tp) end
	-- 向己方玩家发送选择特殊召唤怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local g=eg:FilterSelect(tp,c72192100.filter,1,1,nil,e,tp)
	-- 将选中的「灭绝国王恶魔」设置为当前连锁的对象卡。
	Duel.SetTargetCard(g)
	-- 设置当前连锁的操作信息：特殊召唤所选的1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 特殊召唤效果的处理函数。
function c72192100.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若己方主要怪兽区已无空位，则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取当前连锁的第一个对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以表侧表示将目标「灭绝国王恶魔」特殊召唤到己方场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
