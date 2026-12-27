--ヴァレット・トレーサー
-- 效果：
-- 这个卡名的效果1回合只能使用1次。
-- ①：自己·对方回合，以自己场上1张表侧表示卡为对象才能发动。那张卡破坏，从卡组把「弹丸曳光龙」以外的1只「弹丸」怪兽特殊召唤。这个效果的发动后，直到回合结束时自己不是暗属性怪兽不能从额外卡组特殊召唤。
function c68464358.initial_effect(c)
	-- ①：自己·对方回合，以自己场上1张表侧表示卡为对象才能发动。那张卡破坏，从卡组把「弹丸曳光龙」以外的1只「弹丸」怪兽特殊召唤。（【真实脚本缺陷 / YGO402】e1:SetCategory(CATEGORY_SPECIAL_SUMMON) 漏写了 CATEGORY_DESTROY，应为 CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(68464358,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,68464358)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetTarget(c68464358.sptg)
	e1:SetOperation(c68464358.spop)
	c:RegisterEffect(e1)
end
-- 取对象过滤函数：筛选自己场上表侧表示、且其离场后自己怪兽区至少有1个空位的卡
function c68464358.tgfilter(c,tp)
	-- 判断卡 c 是否表侧表示，且假设 c 离场后自己主要怪兽区仍有空位
	return c:IsFaceup() and Duel.GetMZoneCount(tp,c)>0
end
-- 卡组特殊召唤过滤函数：筛选卡名不为「弹丸曳光龙」（68464358）、属于「弹丸」（0x102）字段且可被通常特殊召唤的怪兽
function c68464358.spfilter(c,e,tp)
	return not c:IsCode(68464358) and c:IsSetCard(0x102) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果①的发动校验与取对象函数：校验自己场上是否存在合法破坏对象及卡组是否存在合法特殊召唤目标
function c68464358.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and c68464358.tgfilter(chkc,tp) end
	-- 发动条件检查：确认自己场上是否存在至少1张符合 tgfilter 的表侧表示卡作为对象
	if chk==0 then return Duel.IsExistingTarget(c68464358.tgfilter,tp,LOCATION_ONFIELD,0,1,nil,tp)
		-- 发动条件检查：确认卡组是否存在至少1只符合 spfilter 的「弹丸」怪兽
		and Duel.IsExistingMatchingCard(c68464358.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 向控制者发送提示信息：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让控制者从自己场上选择1张符合条件的表侧表示卡作为效果对象
	local g=Duel.SelectTarget(tp,c68464358.tgfilter,tp,LOCATION_ONFIELD,0,1,1,nil,tp)
	-- 声明本次连锁的操作信息：破坏所选的1张对象卡（CATEGORY_DESTROY）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 声明本次连锁的操作信息：从自己卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果①的处理函数：破坏对象卡，成功破坏且有怪兽区空位时从卡组特殊召唤1只「弹丸」怪兽，并在之后施加本回合额外卡组暗属性限制
function c68464358.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象卡
	local tc=Duel.GetFirstTarget()
	-- 【真实脚本缺陷 / YGO402】检查对象卡仍与效果有联系，以效果（REASON_EFFECT）破坏该卡并确认自己怪兽区有空位；但 e1 的 SetCategory 仅写了 CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_DESTROY（与卡文及 sptg 中的 SetOperationInfo(0,CATEGORY_DESTROY,...) 不一致）。影响：依赖 IsHasCategory(CATEGORY_DESTROY) 的判定/AI 会漏认此效果包含破坏。正确做法：改为 e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)。
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)~=0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向控制者发送提示信息：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让控制者从自己卡组选择1只符合条件的「弹丸」怪兽
		local g=Duel.SelectMatchingCard(tp,c68464358.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将所选怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
	-- 这个效果的发动后，直到回合结束时自己不是暗属性怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c68464358.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将限制自己从额外卡组特殊召唤非暗属性怪兽的全局持续效果注册到决斗中
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制判定函数：禁止从额外卡组特殊召唤非暗属性怪兽
function c68464358.splimit(e,c)
	return not c:IsAttribute(ATTRIBUTE_DARK) and c:IsLocation(LOCATION_EXTRA)
end
