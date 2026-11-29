--完全なる羽化－究極完全態・グレート・モス
local s,id,o=GetID()
-- 初始化卡片效果：设定苏生限制，注册手卡特召规则(e1)、特殊召唤限制(e2)、特召成功弹回对方全场并可提升攻击力的效果(e3)以及对方召唤·特召怪兽时降低其全部怪兽攻击力的效果(e4/e5)
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡在自己墓地的昆虫族怪兽有6只以上的场合才能从手卡特殊召唤（「完全なる羽化－究極完全態・グレート・モス」的这个方法的特殊召唤1回合只能有1次）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.spcon)
	c:RegisterEffect(e1)
	-- 这张卡不能通常召唤，不用上述方法不能特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e2)
	-- ①：这张卡特殊召唤的场合才能发动。对方场上的卡全部回到手卡。自己墓地有通常怪兽和昆虫族怪兽存在的场合，可以再让这张卡的攻击力上升自己墓地的昆虫族怪兽数量×300。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
	-- ②：只要这张卡在怪兽区域存在，每次对方把怪兽召唤·特殊召唤发动。对方场上的全部表侧表示怪兽的攻击力下降各自等级×100。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_ATKCHANGE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_SUMMON_SUCCESS)
	e4:SetRange(LOCATION_MZONE)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCondition(s.atkcon)
	e4:SetTarget(s.atktg)
	e4:SetOperation(s.atkop)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e5)
end
-- e1的特殊召唤条件：检查自己怪兽区有空位且自己墓地有6只以上昆虫族怪兽
function s.spcon(e,c)
	if c==nil then return true end
	-- 检查自己怪兽区是否有空位，若没有则返回false
	if Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)<=0 then return false end
	-- 统计自己墓地中昆虫族怪兽的数量
	local ct=Duel.GetMatchingGroupCount(Card.IsRace,c:GetControler(),LOCATION_GRAVE,0,nil,RACE_INSECT)
	return ct>=6
end
-- e3的效果对象检查：获取对方场上可返回手卡的卡并确认数量大于0，设置回手卡操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方场上所有能返回手卡的卡
	local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,nil)
	if chk==0 then return g:GetCount()>0 end
	-- 设置操作信息：将对方场上所有可回手卡的卡全部返回手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,g:GetCount(),0,0)
end
-- e3的效果处理：将对方场上的卡全部返回手卡，若成功弹回且墓地同时存在通常怪兽与昆虫族怪兽则可选提升本卡攻击力
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方场上所有能返回手卡的卡
	local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,nil)
	-- 将对方场上的卡以效果返回手卡并确认操作数量不为0
	if Duel.SendtoHand(g,nil,REASON_EFFECT)~=0
		and g:IsExists(Card.IsLocation,1,nil,LOCATION_HAND)
		-- 检查自己墓地是否存在通常怪兽
		and Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_GRAVE,0,1,nil,TYPE_NORMAL)
		-- 检查自己墓地是否存在昆虫族怪兽
		and Duel.IsExistingMatchingCard(Card.IsRace,tp,LOCATION_GRAVE,0,1,nil,RACE_INSECT)
		-- 确认本卡仍与当前连锁相关且表侧表示，并询问玩家是否选择提升本卡攻击力
		and c:IsRelateToChain() and c:IsFaceup() and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		-- 插入效果处理断点，使弹卡与提升攻击力视为不同时处理
		Duel.BreakEffect()
		-- 统计自己墓地中昆虫族怪兽的数量用于计算攻击力上升值
		local atk=Duel.GetMatchingGroupCount(Card.IsRace,tp,LOCATION_GRAVE,0,nil,RACE_INSECT)
		-- 让这张卡的攻击力上升自己墓地的昆虫族怪兽数量×300。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk*300)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
-- 过滤函数：判断怪兽的召唤·特殊召唤玩家是否为sp
function s.cfilter(c,sp)
	return c:IsSummonPlayer(sp)
end
-- e4/e5的发动条件：检查事件中存在由对方召唤·特殊召唤的怪兽且不包含本卡自身
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,1-tp) and not eg:IsContains(e:GetHandler())
end
-- e4/e5的效果对象检查：必发效果直接返回true
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
-- e4/e5的效果处理：遍历对方场上所有表侧表示怪兽，分别赋予其攻击力下降自身等级×100的永续效果
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方怪兽区域所有表侧表示怪兽
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
	-- 遍历对方场上的每一只表侧表示怪兽tc
	for tc in aux.Next(g) do
		-- 使对方的表侧表示怪兽的攻击力下降那只怪兽等级×100的数值。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(-1*(tc:GetLevel()*100))
		tc:RegisterEffect(e1)
	end
end
