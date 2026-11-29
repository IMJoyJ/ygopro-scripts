--Angelechy Endgame Problem
local s,id,o=GetID()
-- 初始化卡片效果函数：注册场地发动效果，以及根据自己魔法与陷阱区域表侧表示「具象天使」怪兽卡数量（1~5张以上）依次解锁的5个效果。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 自己魔法与陷阱区域的表侧表示「具象天使」怪兽卡数量为1张以上的场合在对方准备阶段才能发动：1回合1次，自己从卡组抽1张。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.drcon)
	e2:SetTarget(s.drtg)
	e2:SetOperation(s.drop)
	c:RegisterEffect(e2)
	-- 自己魔法与陷阱区域的表侧表示「具象天使」怪兽卡数量为2张以上的场合适用：对方把怪兽特殊召唤的场合，其放置的怪兽区域由自己选择。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_OPPO_SELECT_SPSUMMON_ZONE)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCondition(s.seqcon)
	e3:SetTargetRange(0,1)
	c:RegisterEffect(e3)
	-- 自己魔法与陷阱区域的表侧表示「具象天使」怪兽卡数量为3张以上的场合适用：1回合1次，自己的「具象天使」陷阱卡在盖放的回合也能发动。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,3))
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e4:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e4:SetRange(LOCATION_FZONE)
	e4:SetCondition(s.actcon)
	e4:SetTargetRange(LOCATION_SZONE,0)
	-- 设置效果适用对象过滤函数：限定为卡名字段包含「具象天使」（0x1e2）的卡。
	e4:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x1e2))
	e4:SetCountLimit(1)
	c:RegisterEffect(e4)
	-- 自己魔法与陷阱区域的表侧表示「具象天使」怪兽卡数量为4张以上的场合，1回合1次，对方把怪兽特殊召唤时才能发动：那些怪兽除外。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,4))
	e5:SetCategory(CATEGORY_REMOVE)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e5:SetRange(LOCATION_FZONE)
	e5:SetCode(EVENT_SPSUMMON_SUCCESS)
	e5:SetCountLimit(1)
	e5:SetCondition(s.rmcon)
	e5:SetTarget(s.rmtg)
	e5:SetOperation(s.rmop)
	c:RegisterEffect(e5)
	-- 自己魔法与陷阱区域的表侧表示「具象天使」怪兽卡数量为5张以上的场合，1回合1次，自己主要阶段才能发动：从额外卡组把1只「具象天使」怪兽特殊召唤。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,5))
	e6:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e6:SetType(EFFECT_TYPE_IGNITION)
	e6:SetRange(LOCATION_FZONE)
	e6:SetCountLimit(1)
	e6:SetCondition(s.spcon)
	e6:SetTarget(s.sptg)
	e6:SetOperation(s.spop)
	c:RegisterEffect(e6)
end
-- 过滤函数：判断卡片是否为表侧表示且原本是怪兽卡的「具象天使」（0x1e2）卡。
function s.tefilter(c)
	return c:IsSetCard(0x1e2) and c:IsCardType(TYPE_MONSTER) and c:IsFaceup()
end
-- 数量条件检查函数：判断自己魔法与陷阱区域是否存在至少ct张表侧表示「具象天使」怪兽卡。
function s.clcon(tp,ct)
	-- 检查自己魔法与陷阱区域满足s.tefilter条件的卡是否达到至少ct张。
	return Duel.IsExistingMatchingCard(s.tefilter,tp,LOCATION_SZONE,0,ct,nil)
end
-- 抽卡效果发动条件：当前为对方回合（准备阶段）且自己魔陷区至少有1张表侧表示「具象天使」怪兽卡。
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方，且自己魔陷区满足至少1张「具象天使」怪兽卡的条件。
	return Duel.GetTurnPlayer()==1-tp and s.clcon(tp,1)
end
-- 抽卡效果目标设定：检查自己是否可以抽1张卡，设置对象玩家与抽卡数量及连锁操作信息。
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家tp是否能够通过效果抽1张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将本次连锁的对象玩家设置为tp。
	Duel.SetTargetPlayer(tp)
	-- 将本次连锁的对象参数（抽卡数量）设置为1。
	Duel.SetTargetParam(1)
	-- 设置本次连锁的抽卡操作信息（tp抽1张卡）。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 抽卡效果处理函数：获取连锁的对象玩家与抽卡数量并执行抽卡。
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出对象玩家p与抽卡数量d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p因效果抽d张卡。
	Duel.Draw(p,d,REASON_EFFECT)
end
-- 选区限制适用条件：检查自己魔陷区是否至少有2张表侧表示「具象天使」怪兽卡。
function s.seqcon(e)
	return s.clcon(e:GetHandlerPlayer(),2)
end
-- 盖放回合发动陷阱适用条件：检查自己魔陷区是否至少有3张表侧表示「具象天使」怪兽卡。
function s.actcon(e,tp,eg,ep,ev,re,r,rp)
	return s.clcon(e:GetHandlerPlayer(),3)
end
-- 过滤函数：判断刚特殊召唤的卡是否由对方召唤且能够被除外。
function s.cfilter(c,tp)
	return c:IsSummonPlayer(1-tp) and c:IsAbleToRemove()
end
-- 除外效果发动条件：本次特召的卡中存在符合条件者，且自己魔陷区至少有4张表侧表示「具象天使」怪兽卡。
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp) and s.clcon(tp,4)
end
-- 除外效果目标设定：筛选出符合条件的对方特召怪兽，将其设为连锁对象并设置除外操作信息。
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=eg:Filter(s.cfilter,nil,tp)
	if chk==0 then return g:GetCount()>0 end
	-- 将筛选出的卡片组g设为当前连锁的广义对象（建立连锁联系）。
	Duel.SetTargetCard(g)
	-- 设置本次连锁的除外操作信息（将卡片组g除外）。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,g:GetCount(),0,0)
end
-- 除外效果处理函数：获取仍与连锁相关且为怪兽的卡，将其表侧表示除外。
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中仍保持联系的对象卡，并过滤出怪兽卡。
	local g=Duel.GetTargetsRelateToChain():Filter(Card.IsType,nil,TYPE_MONSTER)
	if g:GetCount()>0 then
		-- 将卡片组g因效果表侧表示除外。
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	end
end
-- 额外卡组特召效果发动条件：检查自己魔陷区是否至少有5张表侧表示「具象天使」怪兽卡。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return s.clcon(tp,5)
end
-- 过滤函数：筛选额外卡组中可特殊召唤且有可用额外怪兽区格子的「具象天使」（0x1e2）怪兽。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1e2) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己场上是否有可供该额外卡组怪兽特殊召唤的空位。
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 特召效果目标设定：确认额外卡组存在满足条件的怪兽，并设置特殊召唤操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己额外卡组中是否存在满足s.spfilter条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 设置本次连锁的特殊召唤操作信息（从自己额外卡组特召1只怪兽）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 特召效果处理函数：提示并让玩家从额外卡组选择1只符合条件的怪兽特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送选择要特殊召唤的卡的提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己额外卡组选择1只满足s.spfilter条件的「具象天使」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选怪兽在自己场上表侧表示特殊召唤。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
