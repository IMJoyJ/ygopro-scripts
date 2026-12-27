--DDD創始王クロヴィス
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡同调召唤的场合，以自己的除外状态的1只「DD」怪兽为对象才能发动（场上有「契约书」卡存在的场合，也能作为代替从自己墓地作为对象）。那只怪兽特殊召唤。
-- ②：这张卡被除外的场合才能发动。这个回合中，自己的「DD」怪兽向守备表示怪兽攻击的场合，给与对方为攻击力超过那个守备力的数值的战斗伤害。
local s,id,o=GetID()
-- 初始化DDD 创始王 克洛维的效果：添加同调召唤手续、苏生限制，并注册①同调召唤时苏生效果和②被除外时赋予贯穿伤害效果。
function s.initial_effect(c)
	-- 设置同调召唤手续：调整1只＋调整以外的怪兽1只以上。
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 「①：这张卡同调召唤的场合，以自己的除外状态的1只「DD」怪兽为对象才能发动（场上有「契约书」卡存在的场合，也能作为代替从自己墓地作为对象）。那只怪兽特殊召唤。」（这个卡名的①的效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 「②：这张卡被除外的场合才能发动。这个回合中，自己的「DD」怪兽向守备表示怪兽攻击的场合，给与对方为攻击力超过那个守备力的数值的战斗伤害。」
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_REMOVE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetTarget(s.eatg)
	e2:SetOperation(s.eaop)
	-- 【YGO400核查提示/存疑】将②效果注册到卡片上。静态分析提示：②仅赋予本回合贯穿伤害（EFFECT_PIERCE），但eatg未检测能否进入战斗阶段（aux.bpcon/Duel.IsAbleToEnterBP）。查官方数据库（cid=21804，2025-07-26補足情報）当前无针对先攻第1回合、无法进战阶回合、MP2或结束阶段能否发动的专属Q&A；按OCG常见空发裁定，仅赋予战阶效果在无法进入战斗阶段的时段通常不可发动，此处存在裁定隐患，建议核对后续官方Q&A确认是否需补充检测（另注意伤害步骤中仍可发动）。
	c:RegisterEffect(e2)
end
-- ①效果的发动条件：仅当这张卡是以同调召唤方式特殊召唤成功时满足。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- ①效果的苏生过滤函数：判定是否为表侧表示（墓地或除外区）的「DD」怪兽且可被该效果正常特殊召唤。
function s.spfilter(c,e,tp)
	return c:IsFaceupEx() and c:IsSetCard(0xaf)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 条件检测过滤函数：判定场上是否存在表侧表示的「契约书」卡。
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xae)
end
-- ①效果的目标处理：若场上存在表侧表示「契约书」卡则将候选区域从除外区扩展到墓地，检查怪兽区空位和可取对象的「DD」怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local loc=LOCATION_REMOVED
	-- 若双方场上存在表侧表示的「契约书」卡，则在检索范围中追加自己墓地（LOCATION_GRAVE）。
	if Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) then loc=loc+LOCATION_GRAVE end
	if chkc then return chkc:IsLocation(loc) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp) end
	-- 检查自己主要怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查候选区域中是否存在至少1只可作为效果对象并特殊召唤的「DD」怪兽。
		and Duel.IsExistingTarget(s.spfilter,tp,loc,0,1,nil,e,tp) end
	-- 设置选择提示信息为「请选择要特殊召唤的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从候选区域选择1只「DD」怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,s.spfilter,tp,loc,0,1,1,nil,e,tp)
	-- 向引擎登记特殊召唤操作信息，对象为所选的1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的处理函数：若对象卡仍与本连锁关联且未被王家长眠之谷效果限制，则将其表侧表示特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁所选择的第1个对象卡。
	local tc=Duel.GetFirstTarget()
	-- 检查对象卡是否仍与当前连锁保持联系，且通过王家长眠之谷（墓地干涉）的过滤检查。
	if tc:IsRelateToChain() and aux.NecroValleyFilter()(tc) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果的目标处理：检查本回合自己是否尚未成功适用过该卡②的标识效果。
function s.eatg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家tp在当前回合是否没有id对应的FlagEffect，防止同回合重复空发/叠加。
	if chk==0 then return Duel.GetFlagEffect(tp,id)==0 end
end
-- ②效果的处理函数：为自己登记本回合有效的标识效果，并在全场注册持续至回合结束的「DD」怪兽贯穿伤害效果。
function s.eaop(e,tp,eg,ep,ev,re,r,rp)
	-- 为玩家tp注册持续至结束阶段的FlagEffect，标记本回合已适用过②效果。
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
	-- 「这个回合中，自己的「DD」怪兽向守备表示怪兽攻击的场合，给与对方为攻击力超过那个守备力的数值的战斗伤害。」
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_PIERCE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.tg)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将付与贯穿伤害的场地效果注册给玩家tp，本回合之后出场的自己「DD」怪兽同样适用。
	Duel.RegisterEffect(e1,tp)
end
-- 贯穿效果的影响范围过滤函数：判定怪兽是否为「DD」怪兽。
function s.tg(e,c)
	return c:IsSetCard(0xaf)
end
