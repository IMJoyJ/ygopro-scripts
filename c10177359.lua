--無死なる竜の鼓動
-- 效果：
-- ①：只要自己场上有原本等级是8星以上的「轮回虫龙」怪兽存在或者只要对方的场上或墓地有龙族怪兽存在，自己发动的「轮回虫龙」怪兽的效果不会被无效化。
-- ②：1回合1次，从自己的手卡·场上（表侧表示）把1只「轮回虫龙」怪兽或龙族怪兽送去墓地才能发动。和那只怪兽是原本卡名不同并是原本等级相同的1只昆虫族怪兽从卡组加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：注册场地魔法卡的发动效果，并注册①效果（自己发动的「轮回虫龙」怪兽效果不会被无效化的永续效果）和②效果（1回合1次送墓并检索昆虫族怪兽的起动效果）。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：只要自己场上有原本等级是8星以上的「轮回虫龙」怪兽存在或者只要对方的场上或墓地有龙族怪兽存在，自己发动的「轮回虫龙」怪兽的效果不会被无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_DISEFFECT)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCondition(s.nadcon)
	e2:SetValue(s.effectfilter)
	c:RegisterEffect(e2)
	-- ②：1回合1次，从自己的手卡·场上（表侧表示）把1只「轮回虫龙」怪兽或龙族怪兽送去墓地才能发动。和那只怪兽是原本卡名不同并是原本等级相同的1只昆虫族怪兽从卡组加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"检索"
	e3:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCountLimit(1)
	e3:SetCost(s.thcost)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
end
-- 怪兽过滤函数：筛选场上表侧表示、原本等级在8星以上且卡名含有「轮回虫龙」的怪兽。
function s.cfilter1(c)
	return c:IsFaceup() and c:GetOriginalLevel()>=8 and c:IsSetCard(0x1f3)
end
-- 怪兽过滤函数：筛选表侧表示（或在墓地等区域）且属于龙族的怪兽。
function s.cfilter2(c)
	return c:IsFaceupEx() and c:IsRace(RACE_DRAGON)
end
-- ①效果的适用条件判断函数：检查自己怪兽区是否存在8星以上的「轮回虫龙」怪兽，或者对方场上·墓地是否存在龙族怪兽。
function s.nadcon(e)
	-- 检查自己怪兽区是否存在至少1只表侧表示、原本等级8星以上的「轮回虫龙」怪兽。
	return Duel.IsExistingMatchingCard(s.cfilter1,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
		-- 或者检查对方怪兽区或墓地是否存在至少1只龙族怪兽。
		or Duel.IsExistingMatchingCard(s.cfilter2,e:GetHandlerPlayer(),0,LOCATION_MZONE+LOCATION_GRAVE,1,nil)
end
-- ①效果的适用对象过滤函数：检查当前正在连锁处理中的效果是否为自己发动的「轮回虫龙」怪兽的效果。
function s.effectfilter(e,ct)
	local p=e:GetHandlerPlayer()
	-- 从第 ct 环连锁中提取触发效果（te）及其发动玩家（tp）。
	local te,tp=Duel.GetChainInfo(ct,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER)
	local tc=te:GetHandler()
	return tc:IsSetCard(0x1f3) and te:IsActiveType(TYPE_MONSTER) and p==tp
end
-- ②效果的代价过滤函数：筛选手卡或自己场上表侧表示、可作为代价送去墓地的「轮回虫龙」怪兽或龙族怪兽，且卡组中存在与它原本卡名不同、原本等级相同的可检索昆虫族怪兽。
function s.cfilter(c,tp)
	return c:IsFaceupEx() and c:IsType(TYPE_MONSTER) and c:IsAbleToGraveAsCost()
		and (c:IsSetCard(0x1f3) or c:IsRace(RACE_DRAGON))
		-- 检查自己卡组中是否存在满足条件（与作为代价送墓的怪兽原本卡名不同且原本等级相同）的昆虫族怪兽可加入手卡。
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,c:GetOriginalCodeRule(),c:GetOriginalLevel())
end
-- ②效果的检索过滤函数：筛选卡组中与指定卡号原本卡名不同、原本等级等于 lv、属于昆虫族且可以加入手卡的怪兽。
function s.thfilter(c,code,lv)
	return not c:IsOriginalCodeRule(code) and c:GetOriginalLevel()==lv
		and c:IsRace(RACE_INSECT) and c:IsAbleToHand()
end
-- ②效果的发动代价函数：检查手卡或场上表侧表示是否存在满足条件的「轮回虫龙」或龙族怪兽，选择1只记录其原本卡名和原本等级并作为代价送去墓地。
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在检查阶段（chk==0），确认手卡或自己怪兽区存在至少1只符合代价与后续检索条件的目标怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil,tp) end
	-- 向发动玩家发送选择要送去墓地的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让发动玩家从手卡或自己场上选择1只符合条件的「轮回虫龙」怪兽或龙族怪兽。
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil,tp)
	e:SetLabel(g:GetFirst():GetOriginalCodeRule(),g:GetFirst():GetOriginalLevel())
	-- 将所选怪兽作为发动代价（REASON_COST）送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- ②效果的目标设置函数：在检查阶段确认已检查过代价（e:IsCostChecked()），并登记从自己卡组将1张卡加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked() end
	-- 登记效果处理时预计从自己卡组将1张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：让玩家从自己卡组选择1只满足条件的昆虫族怪兽加入手卡，并向对方展示确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家发送选择要加入手卡的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动玩家从卡组中选择1只与代价怪兽原本卡名不同且原本等级相同的昆虫族怪兽。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,e:GetLabel())
	if g:GetCount()>0 then
		-- 将选中的昆虫族怪兽以效果原因（REASON_EFFECT）加入玩家手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示确认加入手卡的昆虫族怪兽。
		Duel.ConfirmCards(1-tp,g)
	end
end
