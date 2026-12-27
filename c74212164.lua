--レイズ・ムーンの刃 シェーナ
-- 效果：
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：把这张卡抽到时，把这张卡给对方观看才能发动。这张卡特殊召唤。
-- ②：这张卡的①的效果特殊召唤的场合，以对方场上1只怪兽为对象才能发动。那只怪兽回到卡组最下面。
-- ③：把这张卡从手卡丢弃才能发动（这个效果发动的回合，自己不能用抽卡以外的方法从卡组把卡加入手卡）。自己抽1张。
local s,id,o=GetID()
-- 注册卡片「盈彩月夜之刃 希耶娜」的3个效果（e1抽到时公开特召，e2由①特召成功时回对方怪兽到卡组底，e3丢弃自身抽1张并限制检索），并注册全局监听ge1用于记录本回合是否曾非抽卡从卡组加入手卡。
function s.initial_effect(c)
	-- ①：把这张卡抽到时，把这张卡给对方观看才能发动。这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_DRAW)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡的①的效果特殊召唤的场合，以对方场上1只怪兽为对象才能发动。那只怪兽回到卡组最下面。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回卡组"
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCondition(s.tdcon)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
	-- ③：把这张卡从手卡丢弃才能发动（这个效果发动的回合，自己不能用抽卡以外的方法从卡组把卡加入手卡）。自己抽1张。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"抽卡效果"
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_HAND)
	e3:SetCountLimit(1,id)
	e3:SetCost(s.drcost)
	e3:SetTarget(s.drtg)
	e3:SetOperation(s.drop)
	c:RegisterEffect(e3)
	if not s.global_check then
		s.global_check=true
		-- （这个效果发动的回合，自己不能用抽卡以外的方法从卡组把卡加入手卡）——通过全局连续效果ge1监听EVENT_TO_HAND来记录本回合非抽卡方式从卡组加手的誓约状态，并在e3的cost中注册EFFECT_CANNOT_TO_HAND。
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_TO_HAND)
		ge1:SetOperation(s.checkop)
		-- 将全局监听效果ge1注册到决斗环境中（player=0）。
		Duel.RegisterEffect(ge1,0)
	end
end
-- 定义全局监听处理函数checkop：遍历本次加入手卡的卡片，若非抽卡原因且原位置为卡组，则给效果发动玩家rp注册本回合标识效果。
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	-- 遍历事件卡片组eg中的每一张卡tc。
	for tc in aux.Next(eg) do
		if not tc:IsReason(REASON_DRAW) and tc:IsPreviousLocation(LOCATION_DECK) then
			-- 给玩家rp注册本卡片id的标识效果，持续至回合结束阶段。
			Duel.RegisterFlagEffect(rp,id,RESET_PHASE+PHASE_END,0,1)
		end
	end
end
-- 定义①效果的发动代价检查：发动时这张卡在手卡中必须尚未处于公开状态。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- 定义①效果的target函数：检查自己怪兽区有空位且本卡可以被特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计将本卡c（1张）特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 定义①效果的处理函数：若本卡仍与本次连锁相关，则将其表侧特殊召唤并标记为SUMMON_VALUE_SELF。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将本卡以特殊召唤方式（附带SUMMON_VALUE_SELF召唤值供②效果判断）表侧特殊召唤到自己场上。
		Duel.SpecialSummon(c,SUMMON_VALUE_SELF,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义②效果的发动条件函数：检查本卡是否是以①效果的特殊召唤方式（SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF）出场的。
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF
end
-- 定义②效果的对象过滤函数：检查卡片是否可以返回卡组。
function s.tdfilter(c)
	return c:IsAbleToDeck()
end
-- 定义②效果的target函数：校验转对象合法性（第77行存在缺位置限定缺陷），检查对方怪兽区存在可回卡组的对象并设置操作信息。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [真实脚本缺陷/YGO304] chkc校验分支仅检查了chkc:IsType(TYPE_MONSTER)、控制者与s.tdfilter，缺少chkc:IsLocation(LOCATION_MZONE)位置限定；与同函数第78/80行Duel.IsExistingTarget/SelectTarget限定的对方怪兽区不一致，暗迁士等转移对象效果可能将对象非法转移至对方魔法·陷阱区视为怪兽的卡或墓地/除外等其他区域的怪兽。应补充chkc:IsLocation(LOCATION_MZONE)。
	if chkc then return chkc:IsType(TYPE_MONSTER) and chkc:IsControler(1-tp) and s.tdfilter(chkc) end
	-- 发动前检查：确认对方怪兽区存在至少1只满足tdfilter且能成为对象的卡。
	if chk==0 then return Duel.IsExistingTarget(s.tdfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己发送选择提示：请选择要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从对方怪兽区选择1只满足tdfilter的怪兽作为对象。
	local g=Duel.SelectTarget(tp,s.tdfilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预计将对象卡g（1张）返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
-- 定义②效果的处理函数：若对象卡仍与连锁相关且为怪兽，将其返回持有者卡组最下面。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果发动时指定的第1个对象卡tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsType(TYPE_MONSTER) then
		-- 以效果原因将对象怪兽tc放回持有者卡组最下面（SEQ_DECKBOTTOM）。
		Duel.SendtoDeck(tc,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
	end
end
-- 定义③效果的发动代价函数：检查本回合自己尚未用抽卡以外的方法从卡组加手，且本卡可被丢弃，然后将本卡从手卡丢弃并注册本回合誓约限制。
function s.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查玩家tp本回合是否没有注册过本卡id的标识效果（即未用抽卡以外方式从卡组把卡加入手卡）。
	if chk==0 then return Duel.GetFlagEffect(tp,id)==0
		and c:IsDiscardable() end
	-- 以代价与丢弃原因将本卡从手卡送去墓地。
	Duel.SendtoGrave(c,REASON_COST+REASON_DISCARD)
	-- （这个效果发动的回合，自己不能用抽卡以外的方法从卡组把卡加入手卡）。自己抽1张。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_TO_HAND)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetTargetRange(1,0)
	-- 将禁止加入手卡效果的目标范围限定在位于卡组（LOCATION_DECK）的卡。
	e1:SetTarget(aux.TargetBoolFunction(Card.IsLocation,LOCATION_DECK))
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为玩家tp注册本回合生效的禁止非抽卡从卡组加手的誓约效果。
	Duel.RegisterEffect(e1,tp)
end
-- 定义③效果的target函数：检查自己能否抽1张卡，设置对象玩家与抽卡数量，并设置抽卡操作信息。
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己（tp）是否可以以效果抽1张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 设置本次连锁的对象玩家为自己（tp）。
	Duel.SetTargetPlayer(tp)
	-- 设置本次连锁的对象参数为1（抽卡数量）。
	Duel.SetTargetParam(1)
	-- 设置操作信息：预计让玩家tp抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 定义③效果的处理函数：读取对象玩家与抽卡数量并执行效果抽卡。
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家p与抽卡数量d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果原因抽d张卡。
	Duel.Draw(p,d,REASON_EFFECT)
end
