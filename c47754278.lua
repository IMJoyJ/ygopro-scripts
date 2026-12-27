--ヘル・ドラゴン
-- 效果：
-- ①：这张卡攻击的回合的结束阶段发动。这张卡破坏。
-- ②：场上的这张卡被破坏送去墓地时，把自己场上1只怪兽解放才能发动。这张卡从墓地特殊召唤。
function c47754278.initial_effect(c)
	-- ①：这张卡攻击的回合的结束阶段发动。这张卡破坏。（【静态诊断/真实缺陷 YGO402】：e1 漏设 e1:SetCategory(CATEGORY_DESTROY)，虽在 destg 中调用了 SetOperationInfo，但依赖 Effect.GetCategory 检测破坏分类的效果无法正确识别，应补设 SetCategory(CATEGORY_DESTROY)。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(47754278,0))  --"破坏"
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c47754278.descon)
	e1:SetTarget(c47754278.destg)
	e1:SetOperation(c47754278.desop)
	c:RegisterEffect(e1)
	-- ②：场上的这张卡被破坏送去墓地时，把自己场上1只怪兽解放才能发动。这张卡从墓地特殊召唤。（【静态诊断/真实缺陷 YGO355】：spcost 可解放额外怪兽区 EMZ 怪兽，而 sptg 使用 Duel.GetLocationCount(tp,LOCATION_MZONE)>-1，在主怪兽区已满且占 EMZ 时会误判为可腾出空位导致空发，应改用 Duel.GetMZoneCount 校验解放后的主怪兽区空位。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(47754278,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c47754278.spcon)
	e2:SetCost(c47754278.spcost)
	e2:SetTarget(c47754278.sptg)
	e2:SetOperation(c47754278.spop)
	c:RegisterEffect(e2)
end
-- 效果①发动条件：检查这张卡本回合是否进行过攻击宣言（攻击被无效也计入攻击宣言次数）
function c47754278.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetAttackAnnouncedCount()~=0
end
-- 效果①的对象处理函数：必发效果在发动检测阶段直接返回 true，并在确认发动时登记破坏操作信息
function c47754278.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置连锁操作信息：登记将自身卡片破坏（CATEGORY_DESTROY，数量1）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end
-- 效果①的效果处理函数：以效果原因破坏这张卡自身
function c47754278.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果原因（REASON_EFFECT）破坏这张卡自身（【静态诊断/真实缺陷 YGO402】：所属效果 e1 未调用 SetCategory(CATEGORY_DESTROY)，仅在 destg 中设置了 SetOperationInfo，依赖效果分类标记（GetCategory）的效果将无法正确识别该破坏效果，应补写 e1:SetCategory(CATEGORY_DESTROY)。）
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end
-- 效果②发动条件：检查这张卡是否因破坏（REASON_DESTROY）且从场上（LOCATION_ONFIELD）送去墓地
function c47754278.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_DESTROY) and e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- 效果②的发动代价函数：检查并解放自己场上1只怪兽作为发动代价（【关联问题】：未配合 Duel.GetMZoneCount 检查解放后是否有可用主怪兽区，EMZ 满场时会与 sptg 共同导致空发风险）
function c47754278.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查自己场上是否存在至少1只可解放的怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,nil,1,nil) end
	-- 让控制者从自己场上选择1只可解放的怪兽
	local g=Duel.SelectReleaseGroup(tp,nil,1,1,nil)
	-- 以代价原因（REASON_COST）将所选怪兽解放
	Duel.Release(g,REASON_COST)
end
-- 效果②的对象处理函数：检查怪兽区空位及自身能否特殊召唤，并登记特殊召唤操作信息（【静态诊断/真实缺陷 YGO355】：使用了过时的 Duel.GetLocationCount>-1 判定）
function c47754278.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 【静态诊断/真实缺陷 YGO355】：检查 Duel.GetLocationCount(tp,LOCATION_MZONE)>-1 在新大师规则下存在漏洞——若自己主怪兽区5格全满且额外怪兽区（EMZ）有怪兽，GetLocationCount 返回 0（>-1 为真），允许发动并解放 EMZ 怪兽后主怪兽区依然满场导致无法特殊召唤而空发；应在 cost/target 中改用 Duel.GetMZoneCount(tp,c)>0（如配合 CheckReleaseGroup 过滤）校验解放后确实能腾出主怪兽区空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置连锁操作信息：登记将自身卡片特殊召唤（CATEGORY_SPECIAL_SUMMON，数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果②的效果处理函数：若这张卡仍与效果有联系，则以表侧表示特殊召唤到自己场上
function c47754278.spop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 将自身从墓地以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(e:GetHandler(),0,tp,tp,false,false,POS_FACEUP)
	end
end
