--メルフィー・ラッシィ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：「童话动物·小海豹」以外的自己场上的表侧表示的兽族怪兽回到手卡的自己·对方回合才能发动。这张卡从手卡特殊召唤。那之后，可以只用这张卡和手卡的「童话动物」怪兽为素材进行同调召唤。
-- ②：自己结束阶段有这张卡在墓地存在的场合，以自己场上1只兽族超量怪兽为对象才能发动。把这张卡作为那只怪兽的超量素材。
function c34800281.initial_effect(c)
	-- ①：「童话动物·小海豹」以外的自己场上的表侧表示的兽族怪兽回到手卡的自己·对方回合才能发动。这张卡从手卡特殊召唤。那之后，可以只用这张卡和手卡的「童话动物」怪兽为素材进行同调召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(34800281,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,34800281)
	e1:SetHintTiming(0,TIMING_CHAIN_END+TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCondition(c34800281.syncon)
	e1:SetTarget(c34800281.syntg)
	e1:SetOperation(c34800281.synop)
	c:RegisterEffect(e1)
	-- ②：自己结束阶段有这张卡在墓地存在的场合，以自己场上1只兽族超量怪兽为对象才能发动。把这张卡作为那只怪兽的超量素材。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(34800281,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,34800282)
	e2:SetCondition(c34800281.xyzcon)
	e2:SetTarget(c34800281.xyztg)
	e2:SetOperation(c34800281.xyzop)
	c:RegisterEffect(e2)
	if not c34800281.global_check then
		c34800281.global_check=true
		-- 全局辅助监听效果 e0：在卡片回到手卡（EVENT_TO_HAND）时触发，为符合条件的一方玩家注册本回合的标识效果，用于记录①效果的发动前提
		local e0=Effect.CreateEffect(c)
		e0:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e0:SetCode(EVENT_TO_HAND)
		e0:SetOperation(c34800281.regop)
		-- 将全局监听效果 e0 注册到决斗场中
		Duel.RegisterEffect(e0,0)
	end
end
-- 回手事件过滤函数：判断卡片是否原本在玩家 tp 的怪兽区、表侧表示、种族含兽族且卡名不是「童话动物·小海豹」
function c34800281.cfilter(c,tp)
	return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
		and (c:GetPreviousRaceOnField()&RACE_BEAST)>0
		and c:IsPreviousPosition(POS_FACEUP) and not c:IsCode(34800281)
end
-- 全局监听的处理函数：遍历双方玩家，若事件组 eg 中存在符合条件的回手兽族怪兽，则为其注册本回合有效的标识效果
function c34800281.regop(e,tp,eg,ep,ev,re,r,rp)
	for p=0,1 do
		if eg:IsExists(c34800281.cfilter,1,nil,p) then
			-- 为玩家 p 注册持续到本回合结束阶段（RESET_PHASE+PHASE_END）的标识效果 34800281
			Duel.RegisterFlagEffect(p,34800281,RESET_PHASE+PHASE_END,0,1)
		end
	end
end
-- ①效果的发动条件：检查玩家 tp 本回合是否已有符合条件的兽族怪兽回到手卡的记录
function c34800281.syncon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定玩家 tp 的标识效果 34800281 数量大于 0
	return Duel.GetFlagEffect(tp,34800281)>0
end
-- ①效果的发动检查与操作信息设置：确认自己怪兽区有空位且自身可以从手卡特殊召唤
function c34800281.syntg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己怪兽区是否存在至少 1 个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计特殊召唤 1 只怪兽（这张卡自身）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 手卡同调素材过滤函数：筛选可以作为同调素材且卡名属于「童话动物」（0x146）字段的怪兽
function c34800281.synhfilter(c,sc,tuner)
	return c:IsCanBeSynchroMaterial(sc,tuner) and c:IsSetCard(0x146)
end
-- 额外卡组同调怪兽过滤函数：检查该同调怪兽能否以自身 mc 和手卡「童话动物」怪兽为素材进行同调召唤，且额外怪兽区/连接端有空位
function c34800281.synfilter(c,mc,tp)
	-- 获取自己手卡中满足同调素材条件且属于「童话动物」字段的怪兽组
	local mg=Duel.GetMatchingGroup(c34800281.synhfilter,tp,LOCATION_HAND,0,nil,c,mc)
	mg:AddCard(mc)
	-- 检查怪兽 c 是否能以 mc 为调整、mg 为素材进行同调召唤，且考虑 mc 离场后有可用位置放置 c
	return c:IsSynchroSummonable(mc,mg) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- ①效果的处理函数：先从手卡特殊召唤自身，成功后可选只用自身和手卡「童话动物」怪兽进行同调召唤
function c34800281.synop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若自身仍与效果相关则特殊召唤到自己场上表侧表示；若未成功则直接返回
	if not c:IsRelateToEffect(e) or Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	-- 检查额外卡组中是否存在可以用自身和手卡「童话动物」怪兽同调召唤的怪兽
	if Duel.IsExistingMatchingCard(c34800281.synfilter,tp,LOCATION_EXTRA,0,1,nil,c,tp)
		-- 询问玩家 tp 是否要进行同调召唤
		and Duel.SelectYesNo(tp,aux.Stringid(34800281,2)) then  --"是否同调召唤？"
		-- 中断当前效果，使之后的同调召唤与前面的特殊召唤自身视为不同时处理
		Duel.BreakEffect()
		-- 提示玩家 tp 选择要特殊召唤的同调怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从额外卡组选择 1 只满足条件的同调怪兽 fc
		local fc=Duel.SelectMatchingCard(tp,c34800281.synfilter,tp,LOCATION_EXTRA,0,1,1,nil,c,tp):GetFirst()
		-- 获取自己手卡中可作为 fc 同调素材的「童话动物」怪兽组 mg
		local mg=Duel.GetMatchingGroup(c34800281.synhfilter,tp,LOCATION_HAND,0,nil,fc,c)
		mg:AddCard(c)
		-- 以自身 c 为调整、mg 为素材对 fc 执行同调召唤
		Duel.SynchroSummon(tp,fc,c,mg)
	end
end
-- ②效果的发动条件：检查当前是否为自己的回合
function c34800281.xyzcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家是否为 tp
	return Duel.GetTurnPlayer()==tp
end
-- 超量怪兽过滤函数：筛选表侧表示的兽族超量怪兽
function c34800281.xyzfilter(c)
	return c:IsType(TYPE_XYZ) and c:IsRace(RACE_BEAST) and c:IsFaceup()
end
-- ②效果的发动检查与取对象操作：确认自己场上有可成为对象的表侧兽族超量怪兽并选择 1 只作为对象
function c34800281.xyztg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c34800281.xyzfilter(chkc) end
	-- 检查自己怪兽区是否存在至少 1 只可成为对象的表侧表示兽族超量怪兽
	if chk==0 then return Duel.IsExistingTarget(c34800281.xyzfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示玩家 tp 选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家 tp 选择自己场上 1 只表侧表示的兽族超量怪兽作为效果对象
	Duel.SelectTarget(tp,c34800281.xyzfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置操作信息：预计离开墓地（CATEGORY_LEAVE_GRAVE）1 张卡（自身 c）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0)
end
-- ②效果的处理函数：若对象和自身仍与效果相关且对象不受本效果免疫，则将自身叠放为该超量怪兽的超量素材
function c34800281.xyzop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取②效果指定的超量怪兽对象 tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and c:IsRelateToEffect(e) and not tc:IsImmuneToEffect(e) then
		-- 将墓地中的自身 c 作为对象超量怪兽 tc 的超量素材叠放。【边界提醒/YGO322】ocgcore 中 card::is_capable_overlay 除衍生物与对方怪兽控制权外，还会校验非场上卡的 STATUS_FORBIDDEN（禁止令）。本卡 c 虽为墓地里的自身而非衍生物/对方卡，但若在连锁中受到禁止令等影响，缺少 c:IsCanOverlay() 校验会导致非法叠放；属低概率极端边界隐患，建议在 if 条件中补充 c:IsCanOverlay()。
		Duel.Overlay(tc,Group.FromCards(c))
	end
end
