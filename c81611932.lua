--六花水月
local s,id,o=GetID()
-- 初始化卡片效果：注册魔法卡发动效果（e1），设置卡名1回合1次的誓约次数限制及代价、目标、处理函数。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。这张卡也能把自己场上1只植物族怪兽解放来发动。①：从卡组选卡名不同而等级相同的2只「六花」怪兽，那之内的1只加入手卡，另1只送去墓地。把怪兽解放来把这张卡发动的场合，再直到回合结束时，自己场上的「六花」怪兽不会成为对方的效果的对象。这张卡发动后，直到回合结束时自己不是植物族超量怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 代价解放过滤函数：筛选己方场上的植物族怪兽，或受「六花来来」（76869711）效果影响的对方场上的表侧表示怪兽。
function s.costfilter(c,tp)
	return (c:IsControler(tp) or c:IsFaceup())
		and (c:IsRace(RACE_PLANT) or c:IsHasEffect(76869711,tp) and c:IsControler(1-tp))
end
-- 发动代价函数：允许玩家选择是否解放1只符合条件的怪兽作为代价，并通过Label记录是否进行了额外解放（1为是，0为否）。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 检查是否存在至少1张满足s.costfilter的可供玩家tp解放的怪兽。
	if Duel.CheckReleaseGroup(tp,s.costfilter,1,nil,tp)
		-- 询问玩家tp是否选择通过解放1只怪兽来发动此卡。
		and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
		-- 发送选择提示消息，提示玩家tp选择要解放的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
		-- 让玩家tp从可选范围中选择1只满足s.costfilter条件的怪兽准备解放。
		local g=Duel.SelectReleaseGroup(tp,s.costfilter,1,1,nil,tp)
		-- 以代价原因（REASON_COST）将选中的怪兽解放。
		Duel.Release(g,REASON_COST)
		e:SetLabel(1)
	else
		e:SetLabel(0)
	end
end
-- 卡组检索过滤函数：筛选「六花」字段的怪兽，且该卡可送去墓地或可加入手卡。
function s.thfilter(c,e,tp)
	return c:IsSetCard(0x141) and c:IsType(TYPE_MONSTER)
		and (c:IsAbleToGrave() or c:IsAbleToHand())
end
-- 组合校验辅助函数：判断卡片c能否加入手卡，同时卡片组g中除c外的另1张卡能否送去墓地。
function s.rthfilter(c,g)
	return c:IsAbleToHand() and g:FilterCount(Card.IsAbleToGrave,c)==1
end
-- 2卡子集校验函数：检查选出的2张卡满足卡名不同、等级相同，且其中1张可回手卡另1张可送去墓地。
function s.sporthGroup(g,e,tp)
	return g:FilterCount(s.rthfilter,nil,g)~=0
		and g:GetClassCount(Card.GetCode)==2
		and g:GetClassCount(Card.GetLevel)==1
end
-- 发动目标函数：检查卡组是否存在满足条件的2只「六花」怪兽组合，并登记送去墓地和加入手卡的操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取玩家tp卡组中所有满足s.thfilter条件的「六花」怪兽卡片组。
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil,e,tp)
	if chk==0 then return g:CheckSubGroup(s.sporthGroup,2,2,e,tp) end
	-- 向引擎声明本次连锁将从tp的卡组把1张卡送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
	-- 向引擎声明本次连锁将从tp的卡组把1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果处理函数：从卡组选2只满足条件的「六花」怪兽分别加入手卡与送去墓地，并根据代价状态赋予抗取对象保护及额外卡组特召限制。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 在效果处理阶段重新获取玩家tp卡组中满足s.thfilter条件的怪兽卡片组。
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil,e,tp)
	if g:CheckSubGroup(s.sporthGroup,2,2,e,tp) then
		-- 发送选择提示消息，提示玩家tp选择要操作的2只「六花」怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
		local sg=g:SelectSubGroup(tp,s.sporthGroup,false,2,2,e,tp)
		if sg then
			-- 发送选择提示消息，提示玩家tp从选出的2只怪兽中选择要加入手卡的1只。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			local tc=sg:FilterSelect(tp,s.rthfilter,1,1,nil,sg):GetFirst()
			-- 将选中的怪兽tc以效果原因加入玩家手卡。
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			-- 向对方玩家公开展示刚加入手卡的怪兽tc。
			Duel.ConfirmCards(1-tp,tc)
			sg:RemoveCard(tc)
			-- 将子集中剩下的另1只怪兽以效果原因送去墓地。
			Duel.SendtoGrave(sg,REASON_EFFECT)
		end
	end
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		if e:GetLabel()==1 then
			-- 把怪兽解放来把这张卡发动的场合，再直到回合结束时，自己场上的「六花」怪兽不会成为对方的效果的对象。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
			e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
			e1:SetTargetRange(LOCATION_MZONE,0)
			e1:SetTarget(s.efftg)
			-- 设置抗取对象效果的值为aux.tgoval（仅免疫对方效果取对象，己方仍可取对象）。
			e1:SetValue(aux.tgoval)
			e1:SetReset(RESET_PHASE+PHASE_END)
			-- 向决斗引擎注册该抗取对象效果，使其在回合结束前对玩家tp生效。
			Duel.RegisterEffect(e1,tp)
		end
		-- 这张卡发动后，直到回合结束时自己不是植物族超量怪兽不能从额外卡组特殊召唤。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_FIELD)
		e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e2:SetTargetRange(1,0)
		e2:SetTarget(s.splimit)
		e2:SetReset(RESET_PHASE+PHASE_END)
		-- 向决斗引擎注册特殊召唤限制效果，使其在回合结束前对玩家tp生效。
		Duel.RegisterEffect(e2,tp)
	end
end
-- 抗取对象保护的目标过滤函数：仅对「六花」字段的怪兽生效。
function s.efftg(e,c)
	return c:IsSetCard(0x141)
end
-- 额外卡组特殊召唤限制的目标函数：禁止从额外卡组特殊召唤植物族超量怪兽以外的怪兽。
function s.splimit(e,c)
	return not (c:IsRace(RACE_PLANT) and c:IsType(TYPE_XYZ)) and c:IsLocation(LOCATION_EXTRA)
end
