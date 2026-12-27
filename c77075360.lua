--ジャンク・スピーダー
-- 效果：
-- 「同调士」调整＋调整以外的怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡同调召唤的场合才能发动（这个效果发动的回合，自己不是同调怪兽不能从额外卡组特殊召唤）。从卡组把「同调士」调整尽可能守备表示特殊召唤（相同等级最多1只）。
-- ②：这个回合同调召唤的这张卡和怪兽进行战斗的攻击宣言时才能发动。这张卡的攻击力直到回合结束时变成原本攻击力的2倍。
function c77075360.initial_effect(c)
	-- 指定同调召唤素材：1只满足tfilter的调整怪兽（「同调士」或带有20932152效果的卡）与1只以上调整以外的任意怪兽。
	aux.AddSynchroProcedure(c,c77075360.tfilter,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：这张卡同调召唤的场合才能发动（这个效果发动的回合，自己不是同调怪兽不能从额外卡组特殊召唤）。从卡组把「同调士」调整尽可能守备表示特殊召唤（相同等级最多1只）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(77075360,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,77075360)
	e1:SetCost(c77075360.spcost)
	e1:SetCondition(c77075360.spcon)
	e1:SetTarget(c77075360.sptg)
	e1:SetOperation(c77075360.spop)
	c:RegisterEffect(e1)
	-- 通过不入连锁且不可被无效(EFFECT_FLAG_CANNOT_DISABLE)的持续触发效果e2，在同调召唤成功时为这张卡注册②效果（确保“这个回合同调召唤的这张卡”才能在攻击宣言时发动②效果）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCondition(c77075360.spcon)
	e2:SetOperation(c77075360.regop)
	c:RegisterEffect(e2)
	-- 注册自定义特召活动计数器77075360，用于检查己方本回合此前是否已从额外卡组特殊召唤过非同调怪兽。
	Duel.AddCustomActivityCounter(77075360,ACTIVITY_SPSUMMON,c77075360.counterfilter)
end
c77075360.material_setcode=0x1017
-- 定义调整素材过滤条件：卡名包含「同调士」(0x1017)或带有卡号20932152赋予的代替效果。
function c77075360.tfilter(c)
	return c:IsSetCard(0x1017) or c:IsHasEffect(20932152)
end
-- 定义活动计数器过滤函数：允许非额外卡组特召或表侧表示的同调怪兽特召；否则计入违反誓约的活动次数。
function c77075360.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsType(TYPE_SYNCHRO) and c:IsFaceup()
end
-- ①效果发动代价(cost)：检查本回合未从额外卡组特召过非同调怪兽，并在发动时施加直到回合结束的“只能从额外卡组特召同调怪兽”的誓约限制。
function c77075360.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自定义活动计数是否为0，即本回合此前未从额外卡组特召过非同调怪兽。
	if chk==0 then return Duel.GetCustomActivityCount(77075360,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这个效果发动的回合，自己不是同调怪兽不能从额外卡组特殊召唤。从卡组把「同调士」调整尽可能守备表示特殊召唤（相同等级最多1只）。②：这个回合同调召唤的这张卡和怪兽进行战斗的攻击宣言时才能发动。这张卡的攻击力直到回合结束时变成原本攻击力的2倍。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c77075360.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将禁止从额外卡组特殊召唤非同调怪兽的誓约效果注册到己方玩家tp上。
	Duel.RegisterEffect(e1,tp)
end
-- 定义特召限制过滤函数：禁止从额外卡组(LOCATION_EXTRA)特殊召唤非同调怪兽(TYPE_SYNCHRO)。
function c77075360.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsType(TYPE_SYNCHRO) and c:IsLocation(LOCATION_EXTRA)
end
-- 检查触发条件：这张卡必须是通过同调召唤(SUMMON_TYPE_SYNCHRO)特殊召唤出来的。
function c77075360.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- 筛选可特召目标：卡名包含「同调士」(0x1017)的调整怪兽，且能够以表侧守备表示被此效果特殊召唤。
function c77075360.filter(c,e,tp)
	return c:IsSetCard(0x1017) and c:IsType(TYPE_TUNER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 检查①效果能否发动：要求自己主要怪兽区至少有1个空位，且卡组存在至少1只符合filter条件的「同调士」调整。
function c77075360.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区当前可用空格数是否大于0。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组是否存在至少1只符合filter条件的可特召「同调士」调整。
		and Duel.IsExistingMatchingCard(c77075360.filter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己卡组特殊召唤怪兽（至少1只）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理：按可用怪兽区空位和卡组中不同等级的数量取最小值作为必须特召数量ct（受青眼精灵龙限制时压为1），选择互不相同等级的「同调士」调整尽量多地守备表示特殊召唤。
function c77075360.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区当前的可用空位数量ft。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 获取自己卡组中全部符合filter条件的「同调士」调整怪兽组g。
	local g=Duel.GetMatchingGroup(c77075360.filter,tp,LOCATION_DECK,0,nil,e,tp)
	if ft<=0 or g:GetCount()==0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	local ct=math.min(g:GetClassCount(Card.GetLevel),ft)
	-- 向己方发送“请选择要特殊召唤的卡”的选择提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 临时设置辅助全局钩子aux.GCheckAdditional为aux.dlvcheck，强制所选怪兽组内各卡等级互不相同。
	aux.GCheckAdditional=aux.dlvcheck
	-- 让己方从g中精确选择ct只等级互不相同的「同调士」调整怪兽。
	local sg=g:SelectSubGroup(tp,aux.TRUE,false,ct,ct)
	-- 清除aux.GCheckAdditional全局钩子，避免影响后续其他效果的选择判定。
	aux.GCheckAdditional=nil
	-- 将选出的怪兽组sg全部以表侧守备表示特殊召唤到自己场上。
	Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 在同调召唤成功时，给这张卡注册一个持续到本回合结束阶段(离场/盖放等会重置)的②攻击宣言时诱发选发效果，并设置同名卡1回合1次限制(77075361)。
function c77075360.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- ②：这个回合同调召唤的这张卡和怪兽进行战斗的攻击宣言时才能发动。这张卡的攻击力直到回合结束时变成原本攻击力的2倍。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(77075360,1))
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,77075361)
	e1:SetCondition(c77075360.atkcon)
	e1:SetOperation(c77075360.atkop)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1)
end
-- 检查②效果发动条件：这张卡与对方怪兽进行战斗（自身攻击且存在攻击对象，或自身成为被攻击对象）。
function c77075360.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断当前是否为“这张卡作为攻击怪兽且并非直接攻击”或“这张卡作为被攻击对象”。
	return c==Duel.GetAttacker() and Duel.GetAttackTarget()~=nil or c==Duel.GetAttackTarget()
end
-- ②效果处理：若这张卡仍与效果关联且表侧表示，则注册单卡效果直到回合结束时把其攻击力变成原本攻击力的2倍。（注：SetReset缺少RESET_DISABLE）
function c77075360.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 这张卡的攻击力直到回合结束时变成原本攻击力的2倍。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(c:GetBaseAttack()*2)
		-- 【真实缺陷/YGO401】仅作用于自身且由自身发动效果赋予的攻击力变化效果(owner==handler)未在SetReset中包含RESET_DISABLE。RESETS_STANDARD不含RESET_DISABLE(effect.h:164)；按官方FAQ 18191，自身效果赋予的攻守变化被效果无效后应永久失效，缺少RESET_DISABLE时在无效解除后(如技能抽取中途离场或结束阶段重置顺序错开)攻击力会错误回弹至原本攻击力2倍。建议改为RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
