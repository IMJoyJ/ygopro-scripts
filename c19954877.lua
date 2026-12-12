--白鴉の深き森
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这个卡名的③的效果1回合只能使用1次。
-- ①：作为这张卡的发动时的效果处理，可以从卡组把1只「白鸦」怪兽加入手卡。
-- ②：只要这张卡在场地区域存在，自己场上的「白鸦」怪兽卡不会被效果破坏。
-- ③：自己结束阶段才能发动。从自己的卡组·墓地把1张「白鸦」陷阱卡在自己场上盖放。
local s,id,o=GetID()
-- 初始化卡片效果：注册发动时检索、场地区域内的抗效破永续效果以及自己结束阶段盖放陷阱卡的效果
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：作为这张卡的发动时的效果处理，可以从卡组把1只「白鸦」怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：只要这张卡在场地区域存在，自己场上的「白鸦」怪兽卡不会被效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTargetRange(LOCATION_ONFIELD,0)
	e2:SetTarget(s.indtg)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合只能使用1次。③：自己结束阶段才能发动。从自己的卡组·墓地把1张「白鸦」陷阱卡在自己场上盖放。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"盖放"
	e3:SetCategory(CATEGORY_SSET)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.setcon)
	e3:SetTarget(s.settg)
	e3:SetOperation(s.setop)
	c:RegisterEffect(e3)
end
-- 检索过滤条件：卡组中可加入手卡的「白鸦」怪兽
function s.thfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x1f1) and c:IsAbleToHand()
end
-- ①效果处理：询问玩家是否从卡组将1只「白鸦」怪兽加入手卡并展示给对方
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己卡组中所有满足条件、可加入手卡的「白鸦」怪兽
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	-- 若卡组存在可检索的「白鸦」怪兽，询问玩家是否执行加入手卡处理
	if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then  --"是否加入手卡？"
		-- 提示玩家选择要加入手卡的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将选中的「白鸦」怪兽因效果加入手卡
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		-- 向对方确认加入手卡的卡
		Duel.ConfirmCards(1-tp,sg)
	end
end
-- ②效果适用对象过滤：场上表侧表示的「白鸦」怪兽卡
function s.indtg(e,c)
	return c:IsFaceup() and c:IsSetCard(0x1f1) and c:IsCardType(TYPE_MONSTER)
end
-- ③效果发动条件：检查当前是否为自己的回合
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家是否为效果控制者自己
	return Duel.GetTurnPlayer()==tp
end
-- 盖放过滤条件：可盖放到自己场上的「白鸦」陷阱卡
function s.setfilter(c)
	return c:IsSetCard(0x1f1) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end
-- ③效果目标检查：确认自己卡组或墓地存在可盖放的「白鸦」陷阱卡
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己卡组·墓地存在至少1张可盖放的「白鸦」陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
end
-- ③效果处理：从自己卡组或墓地选择1张「白鸦」陷阱卡盖放到自己场上
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让玩家从卡组或墓地选择1张不受王家长眠之谷影响且可盖放的「白鸦」陷阱卡
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的「白鸦」陷阱卡盖放到自己场上
		Duel.SSet(tp,g:GetFirst())
	end
end
