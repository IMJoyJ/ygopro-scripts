--翅竜の羽撃
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：从卡组把包含昆虫族怪兽的2只怪兽送去墓地。这张卡的发动后，直到下个回合的结束时，自己不是昆虫族怪兽不能特殊召唤。
-- ②：这张卡在墓地存在的状态，自己把昆虫族怪兽仪式召唤的场合，把这张卡除外才能发动。自己场上的全部「轮回虫龙」怪兽的攻击力·守备力上升800。
local s,id,o=GetID()
-- 注册卡片全部效果：①从卡组把含昆虫族的2只怪兽送去墓地并施加昆虫族特召自肃（与②共用同名卡1回合1次）；②墓地除外使自己场上的「轮回虫龙」怪兽攻守上升800
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：从卡组把包含昆虫族怪兽的2只怪兽送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。②：这张卡在墓地存在的状态，自己把昆虫族怪兽仪式召唤的场合，把这张卡除外才能发动。自己场上的全部「轮回虫龙」怪兽的攻击力·守备力上升800。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"攻守上升"
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.atkcon)
	-- 设置②效果的代价为把墓地的这张卡除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
end
-- 过滤自己卡组中可被送去墓地的怪兽卡
function s.tgfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end
-- 过滤昆虫族怪兽
function s.ctgfilter(c)
	return c:IsRace(RACE_INSECT)
end
-- 子组校验函数：所选卡片组中必须至少包含1只昆虫族怪兽
function s.tgcheck(g)
	return g:IsExists(s.ctgfilter,1,nil)
end
-- ①效果的发动检测与操作信息登记：检查卡组是否存在满足 tgcheck 的2只怪兽组合，并登记送墓操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己卡组中全部可送去墓地的怪兽卡
	local g=Duel.GetMatchingGroup(s.tgfilter,tp,LOCATION_DECK,0,nil)
	if chk==0 then return g:CheckSubGroup(s.tgcheck,2,2) end
	-- 登记本次连锁包含从自己卡组把2张卡送去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,2,tp,LOCATION_DECK)
end
-- ①效果的处理函数：若卡组存在满足条件的组合则选择2只送去墓地，并无论是否成功送墓都施加直到下回合结束时的昆虫族特召限制
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己卡组中全部可送去墓地的怪兽卡
	local g=Duel.GetMatchingGroup(s.tgfilter,tp,LOCATION_DECK,0,nil)
	if g:CheckSubGroup(s.tgcheck,2) then
		-- 向己方客户端发送选择提示：请选择要送去墓地的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		local tg=g:SelectSubGroup(tp,s.tgcheck,false,2,2)
		-- 【防御性提示 YGO308】直接调用 tg:GetCount() 未先对 SelectSubGroup 返回值判空。因第47行已前置 CheckSubGroup(s.tgcheck,2)、tgcheck 为单调存在性判断且 cancelable=false，正常流程下 tg 不会为 nil，但仍建议改为 if tg and tg:GetCount()>0 then 防御空值（另注：第47行 CheckSubGroup 未显式传上限 2，与 target/SelectSubGroup 的 2,2 参数略不对称）
		if tg:GetCount()>0 then
			-- 将选定的2只怪兽以效果原因送去墓地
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
	-- 将上述特殊召唤限制效果注册给玩家 tp（自己）
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制过滤函数：禁止特殊召唤非昆虫族怪兽
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsRace(RACE_INSECT)
end
-- ②效果的触发卡过滤：自己仪式召唤成功的表侧表示昆虫族怪兽
function s.cfilter(c,tp)
	return c:IsSummonPlayer(tp) and c:IsRace(RACE_INSECT) and c:IsSummonType(SUMMON_TYPE_RITUAL) and c:IsFaceup()
end
-- ②效果的发动条件：同时特召成功的怪兽群 eg 中存在满足 cfilter 的怪兽
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- 过滤自己场上表侧表示的「轮回虫龙」怪兽
function s.adfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1f3)
end
-- ②效果的发动检测：检查自己怪兽区是否存在至少1只表侧表示的「轮回虫龙」怪兽
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- chk==0 时返回自己场上是否存在至少1只满足 adfilter 的「轮回虫龙」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.adfilter,tp,LOCATION_MZONE,0,1,nil) end
end
-- ②效果的处理函数：遍历自己场上全部表侧「轮回虫龙」怪兽，使其攻击力与守备力永久上升800（直至离场或变为里侧）
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己场上全部表侧表示的「轮回虫龙」怪兽
	local g=Duel.GetMatchingGroup(s.adfilter,tp,LOCATION_MZONE,0,nil)
	-- 逐只遍历所取得的「轮回虫龙」怪兽卡片组
	for tc in aux.Next(g) do
		-- 自己场上的全部「轮回虫龙」怪兽的攻击力上升800（随后克隆为 EFFECT_UPDATE_DEFENSE 使守备力同样上升800）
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
