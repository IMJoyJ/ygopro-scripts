--轍の魔妖－朧車
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：「辙之魔妖-胧车」在自己场上只能有1只表侧表示存在。
-- ②：这张卡在墓地存在，原本等级是5星的自己的同调怪兽被战斗或者对方的效果破坏的场合才能发动。从自己墓地把1只其他的不死族怪兽除外，这张卡特殊召唤。
-- ③：这张卡从墓地的特殊召唤成功的场合才能发动。这个回合，自己怪兽不会被战斗破坏。
function c30607616.initial_effect(c)
	c:SetUniqueOnField(1,0,30607616)
	-- 添加同调召唤手续：1只调整＋调整以外的怪兽1只以上。
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ③：这张卡从墓地的特殊召唤成功的场合才能发动。这个回合，自己怪兽不会被战斗破坏。【潜在缺陷提示 / YGO400】未检测是否已过战阶或处于无法进入战斗阶段的回合（详情见第20行诊断注释）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(30607616,0))
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,30607616)
	e1:SetCondition(c30607616.condition)
	e1:SetOperation(c30607616.operation)
	-- 【待核实 / 潜在缺陷 YGO400】此可选诱发效果仅赋予「本回合自己怪兽不会被战斗破坏」，但 condition 未排除先攻第1回合、主要阶段2、结束阶段或受 EFFECT_CANNOT_BP 影响无法进战阶等情况，按 OCG 常见空发裁定可能存在非法发动风险。注意：官方 FAQ 明确此效果可在战斗阶段/伤害步骤发动，故修复时切勿直接套用要求 phase<PHASE_BATTLE_START 的 Duel.IsAbleToEnterBP()（会误禁战阶内合法发动），应按排除先攻第1回合、MP2/EP 及 EFFECT_CANNOT_BP 的方式核对官方裁定后处理。
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在，原本等级是5星的自己的同调怪兽被战斗或者对方的效果破坏的场合才能发动。从自己墓地把1只其他的不死族怪兽除外，这张卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(30607616,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,30607617)
	e2:SetCondition(c30607616.spcon)
	e2:SetTarget(c30607616.sptg)
	e2:SetOperation(c30607616.spop)
	c:RegisterEffect(e2)
end
-- ③效果发动条件函数：校验自身之前的位置为墓地（即从墓地特殊召唤成功）。
function c30607616.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_GRAVE)
end
-- ③效果处理函数：注册一个持续至回合结束的场地效果，使自己怪兽区的所有怪兽不会被战斗破坏。
function c30607616.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合，自己怪兽不会被战斗破坏。（同时包含②效果相关函数：spfilter 判定原本等级5星的自己表侧同调怪兽被战斗或对方效果破坏，spcon 排除自身被破坏的情形，rmfilter 筛选墓地其他可除外的不死族怪兽，sptg 校验格子、苏生条件与墓地除外对象并登记信息，spop 受王谷过滤后除外1只并特召自身。）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetValue(1)
	-- 向自己玩家注册直到本回合结束、令自己怪兽区怪兽不会被战斗破坏的场地效果 e1。
	Duel.RegisterEffect(e1,tp)
end
-- 过滤函数：筛选此前为自己场上表侧表示的同调怪兽、原本等级为5星、且因战斗或对方效果被破坏的卡。
function c30607616.spfilter(c,tp)
	return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousControler(tp) and c:GetPreviousTypeOnField()&TYPE_SYNCHRO~=0
		and c:GetOriginalLevel()==5 and (c:IsReason(REASON_BATTLE) or c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp)
end
-- ②效果发动条件函数：确认被破坏的卡组不包含自身且至少有1张符合 spfilter 的卡。
function c30607616.spcon(e,tp,eg,ep,ev,re,r,rp)
	return not eg:IsContains(e:GetHandler()) and eg:IsExists(c30607616.spfilter,1,nil,tp)
end
-- 过滤函数：筛选可被除外的墓地不死族怪兽。
function c30607616.rmfilter(c)
	return c:IsAbleToRemove() and c:IsRace(RACE_ZOMBIE)
end
-- ②效果发动检查函数：校验自己怪兽区有空位、自身可被特殊召唤，且自己墓地存在至少1只其他（排除自身 c）可除外的不死族怪兽。
function c30607616.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 校验自己怪兽区至少有1个空位可供特殊召唤。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 校验自己墓地除自身 c 外至少存在1只可除外的不死族怪兽。
		and Duel.IsExistingMatchingCard(c30607616.rmfilter,tp,LOCATION_GRAVE,0,1,c) end
	-- 登记将自身特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	-- 登记将自己墓地1张卡除外的操作信息（不取对象，目标传 nil）。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果处理函数：提示并让玩家从墓地选择1只不受王谷影响的其他不死族怪兽除外，若成功除外且自身仍与效果关联则表侧特殊召唤自身。
function c30607616.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向自己发送选择提示：请选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1只符合 rmfilter 且不受王家长眠之谷影响的其他不死族怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c30607616.rmfilter),tp,LOCATION_GRAVE,0,1,1,c)
	-- 确认已选卡并成功以效果表侧除外，且自身仍与该效果关联（仍在墓地）。
	if #g>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT)>0 and c:IsRelateToEffect(e) then
		-- 将自身表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
