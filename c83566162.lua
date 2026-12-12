--角竜の修練
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从卡组把2只「轮回虫龙」怪兽加入手卡。那之后，选自己1张手卡送去墓地。那之后，对方的场上或墓地有龙族怪兽存在的场合，可以从自己墓地把1只昆虫族怪兽加入手卡。
-- ②：这张卡在墓地存在的状态，自己把昆虫族怪兽仪式召唤的场合，把这张卡除外才能发动。从卡组把1张「轮回虫龙」场地魔法卡在自己场上表侧表示放置。
local s,id,o=GetID()
-- 初始化卡片效果：注册①的卡片发动效果（从卡组检索2只「轮回虫龙」怪兽、手卡送墓及条件性回收墓地昆虫族怪兽）和②的墓地诱发选发效果（己方仪式召唤昆虫族怪兽时除外自身以放置「轮回虫龙」场地魔法卡），两效果1回合各能使用1次。
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：从卡组把2只「轮回虫龙」怪兽加入手卡。那之后，选自己1张手卡送去墓地。那之后，对方的场上或墓地有龙族怪兽存在的场合，可以从自己墓地把1只昆虫族怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TOGRAVE+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：这张卡在墓地存在的状态，自己把昆虫族怪兽仪式召唤的场合，把这张卡除外才能发动。从卡组把1张「轮回虫龙」场地魔法卡在自己场上表侧表示放置。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"表侧表示放置"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.ftcon)
	-- 设置②效果的发动代价为将墓地中的这张卡除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.fttg)
	e2:SetOperation(s.ftop)
	c:RegisterEffect(e2)
end
-- 过滤条件函数：判断卡组中的卡是否为可加入手卡的「轮回虫龙」怪兽。
function s.thfilter(c)
	return c:IsSetCard(0x1f3) and c:IsAbleToHand() and c:IsType(TYPE_MONSTER)
end
-- ①效果的目标函数：确认卡组存在至少2只可检索的「轮回虫龙」怪兽，并设置检索卡组及手卡送墓的操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认己方卡组存在至少2只可加入手卡的「轮回虫龙」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,2,nil) end
	-- 设置连锁操作信息：预计从己方卡组把2张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK)
	-- 设置连锁操作信息：预计将己方1张手卡送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND)
end
-- 过滤条件函数：判断对方的卡是否为表侧表示（或墓地中公开状态）的龙族怪兽。
function s.omfilter(c)
	return c:IsFaceupEx() and c:IsRace(RACE_DRAGON)
end
-- 过滤条件函数：判断墓地中的卡是否为可加入手卡的昆虫族怪兽。
function s.thfilter2(c)
	return c:IsRace(RACE_INSECT) and c:IsAbleToHand()
end
-- ①效果的处理函数：从卡组把2只「轮回虫龙」怪兽加入手卡并展示后，选1张手卡送去墓地；若送墓成功且对方场上或墓地有龙族怪兽，可再从自己墓地把1只昆虫族怪兽加入手卡。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次检查己方卡组是否仍存在至少2只可加入手卡的「轮回虫龙」怪兽，不足则结束处理。
	if not Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,2,nil) then return end
	-- 向己方玩家发送选择提示信息，提示选择要加入手卡的「轮回虫龙」怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让己方玩家从卡组选择2只可加入手卡的「轮回虫龙」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,2,2,nil)
	-- 将选出的2只怪兽以效果加入己方手卡，并确认至少有1张成功加入。
	if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		-- 向对方玩家展示通过效果加入手卡的2只「轮回虫龙」怪兽。
		Duel.ConfirmCards(1-tp,g)
		-- 向己方玩家发送选择提示信息，提示选择要送去墓地的手卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		-- 让己方玩家从自己手卡中选择1张可送去墓地的卡。
		local dg=Duel.SelectMatchingCard(tp,Card.IsAbleToGrave,tp,LOCATION_HAND,0,1,1,nil)
		-- 洗切己方手卡以重置手卡的公开信息状态。
		Duel.ShuffleHand(tp)
		if dg:GetCount()>0 then
			-- 中断当前效果处理，使检索加入手卡与之后的手卡送墓视为不同时处理。
			Duel.BreakEffect()
			-- 将选中的1张手卡以效果送去墓地，并判断是否成功送去墓地。
			if Duel.SendtoGrave(dg,REASON_EFFECT)~=0
				and dg:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE) then
				-- 获取己方墓地中所有不受「王家长眠之谷」影响且可加入手卡的昆虫族怪兽。
				local gg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter2),tp,LOCATION_GRAVE,0,nil)
				-- 检查对方场上或墓地是否存在龙族怪兽且己方墓地存在可回收的昆虫族怪兽，并询问己方是否将其加入手卡。
				if Duel.IsExistingMatchingCard(s.omfilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,nil) and gg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否加入手卡？"
					-- 中断当前效果处理，使手卡送墓与之后的墓地昆虫族怪兽回收视为不同时处理。
					Duel.BreakEffect()
					-- 向己方玩家发送选择提示信息，提示选择要从墓地加入手卡的昆虫族怪兽。
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
					local sg=gg:Select(tp,1,1,nil)
					-- 为选中的墓地昆虫族怪兽显示被选中的动画提示。
					Duel.HintSelection(sg)
					-- 将选中的己方墓地1只昆虫族怪兽以效果加入己方手卡。
					Duel.SendtoHand(sg,nil,REASON_EFFECT)
				end
			end
		end
	end
end
-- 过滤条件函数：判断刚特殊召唤成功的怪兽c是否为己方表侧表示仪式召唤出的昆虫族怪兽。
function s.cfilter(c,tp)
	return c:IsSummonPlayer(tp) and c:IsRace(RACE_INSECT) and c:IsSummonType(SUMMON_TYPE_RITUAL) and c:IsFaceup()
end
-- ②效果的发动条件函数：判断刚刚特殊召唤成功的怪兽中是否存在己方仪式召唤的昆虫族怪兽。
function s.ftcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- 过滤条件函数：判断卡组中的卡是否为「轮回虫龙」场地魔法卡，且未受禁止使用或同名卡唯一性限制而可放置到己方场上。
function s.stfilter(c,tp)
	return c:IsSetCard(0x1f3) and c:IsType(TYPE_FIELD) and not c:IsForbidden() and c:CheckUniqueOnField(tp)
end
-- ②效果的目标函数：发动时确认己方卡组存在可放置到场上的「轮回虫龙」场地魔法卡。
function s.fttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认己方卡组存在至少1张可放置到己方场上的「轮回虫龙」场地魔法卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.stfilter,tp,LOCATION_DECK,0,1,nil,tp) end
end
-- ②效果的处理函数：从卡组选1张「轮回虫龙」场地魔法卡，若己方场地区域已有卡则按规则送墓后，将其在己方场上表侧表示放置。
function s.ftop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方玩家发送选择提示信息，提示选择要放置到场上的「轮回虫龙」场地魔法卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	-- 让己方玩家从卡组选择1张满足条件的「轮回虫龙」场地魔法卡并取得该卡。
	local tc=Duel.SelectMatchingCard(tp,s.stfilter,tp,LOCATION_DECK,0,1,1,nil,tp):GetFirst()
	if tc then
		-- 获取己方场地区域（魔陷区5号位）当前存在的卡片。
		local fc=Duel.GetFieldCard(tp,LOCATION_SZONE,5)
		if fc then
			-- 将己方场地区域原本存在的卡片因规则送去墓地，以腾出场地魔法区域。
			Duel.SendtoGrave(fc,REASON_RULE)
			-- 中断当前效果处理，使原场地魔法因规则送墓与之后放置新场地魔法视为不同时处理。
			Duel.BreakEffect()
		end
		-- 将选中的「轮回虫龙」场地魔法卡在己方场地区域以表侧表示放置并立刻适用其效果。
		Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
	end
end
