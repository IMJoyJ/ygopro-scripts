--交差する魂
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己·对方的主要阶段才能发动。把1只幻神兽族怪兽上级召唤。那个时候，也能作为自己场上的怪兽的代替而把对方场上的怪兽解放。把对方场上的怪兽解放作上级召唤的场合，以下效果适用。
-- ●这张卡的发动后，直到下个回合的结束时自己1回合只能有1次把幻神兽族怪兽以外的魔法·陷阱·怪兽的效果发动。
function c5253985.initial_effect(c)
	-- ①：自己·对方的主要阶段才能发动。进行1只幻神兽族怪兽的上级召唤。那个时候，也能作为自己场上的怪兽的代替而把对方场上的怪兽解放。把对方场上的怪兽解放作上级召唤的场合，以下效果适用。●这张卡的发动后，直到下个回合的结束时自己1回合只能有1次把幻神兽族怪兽以外的魔法·陷阱·怪兽的效果发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(5253985,0))
	e1:SetCategory(CATEGORY_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e1:SetCountLimit(1,5253985+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c5253985.sumcon)
	e1:SetTarget(c5253985.sumtg)
	e1:SetOperation(c5253985.sumop)
	c:RegisterEffect(e1)
end
-- 发动条件函数：限定只能在自己或对方的主要阶段1或主要阶段2发动
function c5253985.sumcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前所处的决斗阶段
	local ph=Duel.GetCurrentPhase()
	return (ph==PHASE_MAIN1 or ph==PHASE_MAIN2)
end
-- 上级召唤过滤函数：筛选幻神兽族怪兽，临时赋予可使用对方怪兽作额外解放祭品的效果并检测其是否可被召唤。【含脚本缺陷 YGO302】临时 e1 设置了 SetRange 却缺少 EFFECT_FLAG_SINGLE_RANGE
function c5253985.sumfilter(c,ec)
	if not c:IsRace(RACE_DIVINE) then return false end
	-- 为幻神兽族怪兽临时赋予 EFFECT_ADD_EXTRA_TRIBUTE 效果，允许把对方场上表侧攻击或里侧守备怪兽作为上级召唤的祭品代替
	local e1=Effect.CreateEffect(ec)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_ADD_EXTRA_TRIBUTE)
	-- 【真实脚本缺陷 YGO302】为单卡永续效果 e1 设置了 SetRange(LOCATION_HAND)，但未设置 EFFECT_FLAG_SINGLE_RANGE。经核查 ocgcore effect.cpp 第64行，EFFECT_TYPE_SINGLE 仅在带有 EFFECT_FLAG_SINGLE_RANGE 时才会检查 in_range(phandler)，故该 SetRange 限制实际不生效；应补上 EFFECT_FLAG_SINGLE_RANGE（虽因后续立刻 e1:Reset() 常规下不暴露问题，但属确切旗标漏写）
	e1:SetRange(LOCATION_HAND)
	e1:SetTargetRange(0,LOCATION_MZONE)
	e1:SetValue(POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e1)
	local res=c:IsSummonable(true,nil,1)
	e1:Reset()
	return res
end
-- 目标函数：检查手卡是否存在可按此效果上级召唤的幻神兽族怪兽，并设置召唤操作信息
function c5253985.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己手卡存在至少1只满足 sumfilter 的幻神兽族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c5253985.sumfilter,tp,LOCATION_HAND,0,1,nil,e:GetHandler()) end
	-- 设置连锁操作信息：预计进行1次通常召唤
	Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,0,0)
end
-- 处理函数：选择1只幻神兽族怪兽赋予对方怪兽作为额外解放祭品的效果，注册召唤成功/被无效监听以在解放对方怪兽时施加后续发动限制，并立即进行上级召唤。【注意】另有 e1/e2 重置写死 RESET_PHASE+PHASE_MAIN1（主2发动时重置时机错误）与 limitop 中动态调用 AddCustomActivityCounter 等潜在缺陷
function c5253985.sumop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向发动玩家提示选择要召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)  --"请选择要召唤的卡"
	-- 从自己手卡选择1只满足上级召唤条件的幻神兽族怪兽
	local tc=Duel.SelectMatchingCard(tp,c5253985.sumfilter,tp,LOCATION_HAND,0,1,1,nil,c):GetFirst()
	if tc then
		-- 为选中的幻神兽族怪兽赋予 EFFECT_ADD_EXTRA_TRIBUTE，使其能把对方场上怪兽作为解放祭品进行上级召唤
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_ADD_EXTRA_TRIBUTE)
		-- 【真实脚本缺陷 YGO302】为单卡永续效果 e1 设置了 SetRange(LOCATION_HAND)，但未设置 EFFECT_FLAG_SINGLE_RANGE。经核查 ocgcore effect.cpp 第64行，缺少该旗标时 SetRange 范围限制不会生效（仅靠 RESET_EVENT+RESETS_STANDARD 兜底离手重置），应在 e1 上补充 SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e1:SetRange(LOCATION_HAND)
		e1:SetTargetRange(0,LOCATION_MZONE)
		e1:SetValue(POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 注册全局持续监听效果 e1（EVENT_SUMMON_SUCCESS），在随后的上级召唤成功时调用 limitop 检查是否解放了对方怪兽。【脚本隐患】此局部变量 e1 遮蔽了前一个 e1，且 SetReset 写死为 RESET_PHASE+PHASE_MAIN1，在主要阶段2发动时重置时机与预期不符，亦未校验 eg 中怪兽是否为刚刚选择的 tc
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_SUMMON_SUCCESS)
		e1:SetReset(RESET_PHASE+PHASE_MAIN1)
		e1:SetOperation(c5253985.limitop)
		-- 向玩家 tp 注册用于检测上级召唤成功的持续效果 e1
		Duel.RegisterEffect(e1,tp)
		-- 注册全局持续监听效果 e2（EVENT_SUMMON_NEGATED），在召唤被无效时重置清理对应的 e1。【脚本隐患】SetReset 同样写死为 RESET_PHASE+PHASE_MAIN1，与允许在主要阶段2发动的条件不符
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_SUMMON_NEGATED)
		e2:SetOperation(c5253985.rstop)
		e2:SetLabelObject(e1)
		e2:SetReset(RESET_PHASE+PHASE_MAIN1)
		-- 向玩家 tp 注册用于召唤被无效时清理监听的持续效果 e2
		Duel.RegisterEffect(e2,tp)
		-- 忽略通常召唤次数限制，令玩家 tp 对选中的幻神兽族怪兽 tc 立即进行上级召唤（至少需要1个解放祭品）
		Duel.Summon(tp,tc,true,nil,1)
	end
end
-- 素材过滤函数：判定被解放的素材其之前的控制者是否为对方玩家（1-tp）
function c5253985.cfilter(c,tp)
	return c:IsPreviousControler(1-tp)
end
-- 召唤成功监听回调：若本次上级召唤的素材包含对方场上的怪兽，则注册自定义活动计数并施加直到下个回合结束时的发动限制效果，最后重置自身
function c5253985.limitop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=eg:GetFirst()
	local g=tc:GetMaterial()
	if g and g:IsExists(c5253985.cfilter,1,nil,tp) then
		-- 注册自定义活动计数器以追踪玩家本回合是否已发动过幻神兽族怪兽以外的效果。【脚本隐患】惯例应在 initial_effect 中注册，在结算回调里注册可能导致此前已发生的发动未被计入或行为异常
		Duel.AddCustomActivityCounter(5253985,ACTIVITY_CHAIN,c5253985.chainfilter)
		-- ●这张卡的发动后，直到下个回合的结束时自己1回合只能有1次把幻神兽族怪兽以外的魔法·陷阱·怪兽的效果发动。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_FIELD)
		e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e3:SetCode(EFFECT_CANNOT_ACTIVATE)
		e3:SetTargetRange(1,0)
		e3:SetCondition(c5253985.actcon)
		e3:SetValue(c5253985.aclimit)
		e3:SetReset(RESET_PHASE+PHASE_END,2)
		-- 向玩家 tp 注册直到下个回合结束时生效的发动限制效果 e3
		Duel.RegisterEffect(e3,tp)
	end
	e:Reset()
end
-- 召唤被无效监听回调：重置清理关联的 e1 并重置自身
function c5253985.rstop(e,tp,eg,ep,ev,re,r,rp)
	local e1=e:GetLabelObject()
	if e1 then e1:Reset() end
	e:Reset()
end
-- 自定义活动计数过滤函数：仅幻神兽族怪兽的效果返回 true（不计数），其余效果返回 false（计入次数）
function c5253985.chainfilter(re,tp,cid)
	return re:IsActiveType(TYPE_MONSTER) and re:GetHandler():IsRace(RACE_DIVINE)
end
-- 发动限制生效条件：检查玩家 tp 本回合是否已经发动过幻神兽族怪兽以外的效果
function c5253985.actcon(e)
	local tp=e:GetHandlerPlayer()
	-- 判定自定义活动计数器计数是否不为0（即本回合已用掉1次非幻神兽族效果的发动机会）
	return Duel.GetCustomActivityCount(5253985,tp,ACTIVITY_CHAIN)~=0
end
-- 发动限制判定函数：禁止再发动非幻神兽族怪兽的效果（包括魔法·陷阱与其他种族怪兽效果）
function c5253985.aclimit(e,re,tp)
	return not (re:IsActiveType(TYPE_MONSTER) and re:GetHandler():IsRace(RACE_DIVINE))
end
