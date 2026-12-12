--翅竜の羽撃
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：从卡组把包含昆虫族怪兽的2只怪兽送去墓地。这张卡的发动后，直到下个回合的结束时，自己不是昆虫族怪兽不能特殊召唤。
-- ②：这张卡在墓地存在的状态，自己把昆虫族怪兽仪式召唤的场合，把这张卡除外才能发动。自己场上的全部「轮回虫龙」怪兽的攻击力·守备力上升800。
local s,id,o=GetID()
-- 卡片初始化函数：注册①卡组堆墓效果与②墓地除外提升「轮回虫龙」怪兽攻守的效果，两者共用1回合1次的使用限制
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：从卡组把包含昆虫族怪兽的2只怪兽送去墓地。这张卡的发动后，直到下个回合的结束时，自己不是昆虫族怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的状态，自己把昆虫族怪兽仪式召唤的场合，把这张卡除外才能发动。自己场上的全部「轮回虫龙」怪兽的攻击力·守备力上升800。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"攻守上升"
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.atkcon)
	-- 设置②效果的发动代价：将墓地中的这张卡除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
end
-- 过滤函数：判断卡片是否为可被送去墓地的怪兽
function s.tgfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end
-- 过滤函数：判断怪兽的种族是否为昆虫族
function s.ctgfilter(c)
	return c:IsRace(RACE_INSECT)
end
-- 组合检验函数：确认选出的怪兽组中至少包含1只昆虫族怪兽
function s.tgcheck(g)
	return g:IsExists(s.ctgfilter,1,nil)
end
-- ①效果的发动目标检查：确认卡组中存在包含昆虫族怪兽的2只可送去墓地的怪兽，并宣告送去墓地的操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己卡组中所有可送去墓地的怪兽
	local g=Duel.GetMatchingGroup(s.tgfilter,tp,LOCATION_DECK,0,nil)
	if chk==0 then return g:CheckSubGroup(s.tgcheck,2,2) end
	-- 设置操作信息：宣告将从自己卡组把2只卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,2,tp,LOCATION_DECK)
end
-- ①效果的处理函数：从卡组选包含昆虫族的2只怪兽送去墓地，并注册直到下个回合结束时的昆虫族特召自肃
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己卡组中所有可送去墓地的怪兽
	local g=Duel.GetMatchingGroup(s.tgfilter,tp,LOCATION_DECK,0,nil)
	if g:CheckSubGroup(s.tgcheck,2) then
		-- 发送选择提示：提示控制者选择要送去墓地的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		local tg=g:SelectSubGroup(tp,s.tgcheck,false,2,2)
		if tg:GetCount()>0 then
			-- 用效果将选中的2只怪兽从卡组送去墓地
			Duel.SendtoGrave(tg,REASON_EFFECT)
		end
	end
	-- 这张卡的发动后，直到下个回合的结束时，自己不是昆虫族怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(aux.Stringid(id,2))  --"「翅龙的羽击」效果适用中"
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END,2)
	-- 为控制者注册直到下个回合结束阶段为止“不是昆虫族怪兽不能特殊召唤”的誓约限制
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制条件函数：禁止特殊召唤非昆虫族怪兽
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsRace(RACE_INSECT)
end
-- 过滤函数：判断怪兽是否为自己以表侧表示仪式召唤成功的昆虫族怪兽
function s.cfilter(c,tp)
	return c:IsSummonPlayer(tp) and c:IsRace(RACE_INSECT) and c:IsSummonType(SUMMON_TYPE_RITUAL) and c:IsFaceup()
end
-- ②效果的发动条件检查：确认自己刚把昆虫族怪兽仪式召唤成功
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- 过滤函数：判断卡片是否为自己场上表侧表示的「轮回虫龙」怪兽
function s.adfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1f3)
end
-- ②效果的目标检查：确认自己场上存在表侧表示的「轮回虫龙」怪兽
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己场上至少存在1只表侧表示的「轮回虫龙」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.adfilter,tp,LOCATION_MZONE,0,1,nil) end
end
-- ②效果的处理函数：将自己场上所有表侧表示「轮回虫龙」怪兽的攻击力和守备力各上升800
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己场上所有表侧表示的「轮回虫龙」怪兽
	local g=Duel.GetMatchingGroup(s.adfilter,tp,LOCATION_MZONE,0,nil)
	-- 遍历自己场上的每一只「轮回虫龙」怪兽以分别施加攻守增益效果
	for tc in aux.Next(g) do
		-- 自己场上的全部「轮回虫龙」怪兽的攻击力·守备力上升800。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(800)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		tc:RegisterEffect(e2)
	end
end
