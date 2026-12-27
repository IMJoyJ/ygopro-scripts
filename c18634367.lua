--スクリーン・オブ・レッド
-- 效果：
-- 这张卡的控制者在每次自己结束阶段支付1000基本分。不能支付1000基本分的场合这张卡破坏。
-- ①：只要这张卡在魔法与陷阱区域存在，对方怪兽不能攻击宣言。
-- ②：以自己墓地1只1星调整为对象才能发动。这张卡破坏，那只怪兽特殊召唤。这个效果在场上有「红莲魔龙」存在的场合才能发动和处理。
function c18634367.initial_effect(c)
	-- 记录此卡文本中记载了卡名「红莲魔龙」（70902743）
	aux.AddCodeList(c,70902743)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,0x28)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在魔法与陷阱区域存在，对方怪兽不能攻击宣言。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	c:RegisterEffect(e2)
	-- 这张卡的控制者在每次自己结束阶段支付1000基本分。不能支付1000基本分的场合这张卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c18634367.mtcon)
	e3:SetOperation(c18634367.mtop)
	c:RegisterEffect(e3)
	-- ②：以自己墓地1只1星调整为对象才能发动。这张卡破坏，那只怪兽特殊召唤。这个效果在场上有「红莲魔龙」存在的场合才能发动和处理。（真实脚本缺陷 YGO402：e4 的 SetCategory 漏写 +CATEGORY_DESTROY，与 sptg/spop 的破坏自身操作不符）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(18634367,0))  --"特殊召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetHintTiming(0,TIMING_END_PHASE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCondition(c18634367.spcon)
	e4:SetTarget(c18634367.sptg)
	e4:SetOperation(c18634367.spop)
	c:RegisterEffect(e4)
end
-- 维持代价触发条件：当前为控制者自己的回合
function c18634367.mtcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否为自己的回合
	return Duel.GetTurnPlayer()==tp
end
-- 维持代价处理：若能支付1000基本分则支付，否则因代价原因破坏自身
function c18634367.mtop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己是否能支付1000点基本分
	if Duel.CheckLPCost(tp,1000) then
		-- 让控制者支付1000点基本分
		Duel.PayLPCost(tp,1000)
	else
		-- 不能支付基本分时，以代价原因（REASON_COST）破坏自身
		Duel.Destroy(e:GetHandler(),REASON_COST)
	end
end
-- 过滤函数：筛选表侧表示的「红莲魔龙」（70902743）
function c18634367.cfilter(c)
	return c:IsFaceup() and c:IsCode(70902743)
end
-- ②效果发动条件：自身不在本次发动的连锁中，且双方场上存在表侧表示的「红莲魔龙」
function c18634367.spcon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_CHAINING)
		-- 检查双方场上是否至少存在1只表侧表示的「红莲魔龙」
		and Duel.IsExistingMatchingCard(c18634367.cfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end
-- 过滤函数：筛选自己墓地中可特殊召唤的1星调整怪兽
function c18634367.filter(c,e,tp)
	return c:IsLevel(1) and c:IsType(TYPE_TUNER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果目标检查：确认自身可被破坏、自己怪兽区有空位且墓地存在满足 filter 条件的1星调整怪兽
function c18634367.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c18634367.filter(chkc,e,tp) end
	-- 检查自身是否可被破坏且自己怪兽区至少有1个空位
	if chk==0 then return e:GetHandler():IsDestructable() and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在可成为对象并满足 filter 条件的1星调整怪兽
		and Duel.IsExistingTarget(c18634367.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己玩家发送提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只1星调整怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c18634367.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记破坏自身的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
	-- 登记特殊召唤对象怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果处理：再次确认场上有「红莲魔龙」存在，破坏自身后将对象1星调整表侧表示特殊召唤（真实脚本缺陷 YGO402：e4 注册时 SetCategory 漏写 +CATEGORY_DESTROY）
function c18634367.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时若双方场上不再有表侧表示的「红莲魔龙」，则不处理直接结束
	if not Duel.IsExistingMatchingCard(c18634367.cfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) then return end
	local c=e:GetHandler()
	-- 获取当前连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 检查自身是否仍与效果相关联并因效果破坏自身，若成功且对象仍相关联则继续处理（真实脚本缺陷 YGO402：发动型效果 e4 调用了 Duel.Destroy 且 sptg 已登记 CATEGORY_DESTROY，但 e4:SetCategory 未包含 CATEGORY_DESTROY）
	if c:IsRelateToEffect(e) and Duel.Destroy(c,REASON_EFFECT)~=0 and tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
