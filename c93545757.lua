--アクア・リヴァイアサン＠マリンセス
local s,id,o=GetID()
-- 初始化卡片效果：添加苏生限制，注册手卡公开检索并丢弃手卡、仪式召唤成功时弹回对方场上卡以及对方场上怪兽攻击力下降1000的效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 这个卡名的①的效果1回合只能使用1次。①：把手卡的这张卡给对方观看才能发动。从卡组把仪式怪兽以外的1张「海晶少女」卡加入手卡。那之后，选自己1张手卡丢弃。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_HANDES_SELF)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.thcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡仪式召唤的场合才能发动。选最多有自己场上的表侧表示「海晶少女」怪兽数量的对方场上的卡回到手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.rthcon)
	e2:SetTarget(s.rthtg)
	e2:SetOperation(s.rthop)
	c:RegisterEffect(e2)
	-- ③：只要这张卡在怪兽区域存在，对方场上的怪兽的攻击力下降1000。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(0,LOCATION_MZONE)
	e3:SetValue(-1000)
	c:RegisterEffect(e3)
end
-- ①效果的代价函数：检查手卡中的自身是否处于未公开状态。
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- 过滤条件：判断是否为可加入手卡且非仪式怪兽的「海晶少女」卡。
function s.thfilter(c)
	local typ=c:GetType()
	return c:IsSetCard(0x12b) and c:IsAbleToHand() and typ&(TYPE_RITUAL+TYPE_MONSTER)~=(TYPE_RITUAL+TYPE_MONSTER)
end
-- ①效果的目标设定函数：检查卡组是否存在满足条件的「海晶少女」卡，并登记检索及丢弃手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否存在可加入手卡的非仪式怪兽「海晶少女」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向引擎登记连锁操作信息：从卡组将1张卡加入自己手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	-- 向引擎登记连锁操作信息：自己丢弃1张手卡。
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
end
-- ①效果的处理函数：从卡组把1张符合条件的「海晶少女」卡加入手卡并向对方公开确认，随后中断连锁效果并丢弃自己1张手卡。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送提示信息，要求选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从卡组选择1张符合条件的「海晶少女」卡。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 将选中的卡加入手卡，并确认其成功进入手卡。
	if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 and g:GetFirst():IsLocation(LOCATION_HAND) then
		-- 给对方玩家确认从卡组加入手卡的卡。
		Duel.ConfirmCards(1-tp,g)
		-- 向自己发送提示信息，要求选择要丢弃的手卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
		-- 让玩家从自己手卡中选择1张可以因效果丢弃的卡。
		local dg=Duel.SelectMatchingCard(tp,Card.IsDiscardable,tp,LOCATION_HAND,0,1,1,nil,REASON_DISCARD+REASON_EFFECT)
		if dg:GetCount()>0 then
			-- 中断当前效果处理，使后续丢弃手卡的处理视为与检索不同时进行。
			Duel.BreakEffect()
			-- 洗切自己的手卡。
			Duel.ShuffleHand(tp)
			-- 以效果丢弃为原因将选中的手卡送去墓地。
			Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD)
		end
	end
end
-- ②效果的发动条件函数：判断自身是否为通过仪式召唤特殊召唤出场。
function s.rthcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
-- 过滤条件：判断是否为自己场上表侧表示的「海晶少女」怪兽。
function s.ctfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x12b) and c:IsCardType(TYPE_MONSTER)
end
-- ②效果的目标设定函数：统计自己场上表侧「海晶少女」怪兽数，确认对方场上存在可弹回手卡的卡并登记操作信息。
function s.rthtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 统计自己场上表侧表示的「海晶少女」怪兽数量。
	local ct=Duel.GetMatchingGroupCount(s.ctfilter,tp,LOCATION_ONFIELD,0,nil)
	-- 检查自己场上是否有表侧「海晶少女」怪兽且对方场上至少有1张可返回手卡的卡。
	if chk==0 then return ct>0 and Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向引擎登记连锁操作信息：使对方场上的至少1张卡返回手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,1-tp,LOCATION_ONFIELD)
end
-- ②效果的处理函数：重新统计自己场上「海晶少女」怪兽数量，选择最多该数量的对方场上卡并使其返回手卡。
function s.rthop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取自己场上表侧表示的「海晶少女」怪兽数量作为可弹回上限。
	local ct=Duel.GetMatchingGroupCount(s.ctfilter,tp,LOCATION_ONFIELD,0,nil)
	-- 若己方数量为0或对方场上没有可弹回的卡则直接结束处理。
	if ct<=0 or not Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil) then return end
	-- 向自己发送提示信息，要求选择要返回手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让玩家从对方场上选择1张以上最多ct张可返回手卡的卡。
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,ct,nil)
	if g:GetCount()>0 then
		-- 为选中的对方卡片播放被选为对象的提示动画。
		Duel.HintSelection(g)
		-- 以效果为原因将选中的对方卡片全部返回持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
