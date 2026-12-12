--白鴉の森の炎魔
-- 效果：
-- 这个卡名的①的方法的特殊召唤1回合只能有1次，②③的效果1回合各能使用1次。
-- ①：自己场上有「白鸦」卡存在的场合，这张卡可以从手卡特殊召唤。
-- ②：这张卡召唤·特殊召唤的场合才能发动。从卡组把1张「白鸦」魔法·陷阱卡或「罪宝」卡加入手卡。
-- ③：以自己或对方的魔法与陷阱区域1张「白鸦」怪兽卡或者7·8星的怪兽卡为对象才能发动。那张卡在自己场上特殊召唤。
local s,id,o=GetID()
-- 初始化卡牌效果：注册①自身的特殊召唤规则、②召唤·特殊召唤时检索「白鸦」魔陷或「罪宝」卡的效果、以及③以双方魔陷区指定怪兽卡为对象在己方场上特殊召唤的效果。
function s.initial_effect(c)
	-- 这个卡名的①的方法的特殊召唤1回合只能有1次。①：自己场上有「白鸦」卡存在的场合，这张卡可以从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"这张卡特殊召唤"
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.spcon)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡召唤·特殊召唤的场合才能发动。从卡组把1张「白鸦」魔法·陷阱卡或「罪宝」卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"检索"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	-- 这个卡名的③的效果1回合只能使用1次。③：以自己或对方的魔法与陷阱区域1张「白鸦」怪兽卡或者7·8星的怪兽卡为对象才能发动。那张卡在自己场上特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"特殊召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id+o*2)
	e4:SetTarget(s.spstg)
	e4:SetOperation(s.spsop)
	c:RegisterEffect(e4)
end
-- 过滤条件：检查是否为表侧表示的「白鸦」卡。
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1f1)
end
-- ①特殊召唤规则的条件函数：检查自己怪兽区域是否有空位，且自己场上存在表侧表示的「白鸦」卡。
function s.spcon(e,c)
	if c==nil then return true end
	-- 检查这张卡控制者的怪兽区域是否至少有1个可用空位。
	return Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0 and
		-- 检查这张卡控制者的场上是否存在至少1张表侧表示的「白鸦」卡。
		Duel.IsExistingMatchingCard(s.cfilter,c:GetControler(),LOCATION_ONFIELD,0,1,nil)
end
-- 过滤可被②效果检索的卡：必须是「白鸦」魔法·陷阱卡或「罪宝」卡，且可以加入手卡。
function s.thfilter(c)
	return (c:IsSetCard(0x1f1) and c:IsType(TYPE_SPELL+TYPE_TRAP) or c:IsSetCard(0x19e)) and c:IsAbleToHand()
end
-- ②效果的目标检查函数：检查己方卡组是否存在可检索的「白鸦」魔陷或「罪宝」卡，并登记加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在确认是否可发动时，检查己方卡组是否存在至少1张符合检索条件的「白鸦」魔法·陷阱卡或「罪宝」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记②效果的操作信息：预计从自己卡组把1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：从己方卡组选择1张「白鸦」魔法·陷阱卡或「罪宝」卡加入手卡，并给对方确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示，指示玩家选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己在己方卡组中选择1张符合条件的「白鸦」魔法·陷阱卡或「罪宝」卡。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果将选中的卡加入持有者的手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡展示给对方玩家确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 过滤③效果的目标卡：必须是原本种类为怪兽的卡，属于「白鸦」字段或原本等级为7·8星，当前为表侧表示且可以被自己特殊召唤。
function s.sfilter(c,e,tp)
	local lv=c:GetOriginalLevel()
	return c:IsCardType(TYPE_MONSTER)
		and (c:IsSetCard(0x1f1) or lv>6 and lv<9)
		and c:IsFaceup() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的取对象及发动检查函数：检查己方怪兽区域有空位且双方魔法与陷阱区域存在至少1张符合条件的目标卡。
function s.spstg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and s.sfilter(chkc,e,tp) end
	-- 在确认是否可发动时，检查己方怪兽区域是否至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 同时检查自己或对方的魔法与陷阱区域是否存在至少1张可成为对象的符合条件的怪兽卡。
		and Duel.IsExistingTarget(s.sfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,nil,e,tp) end
	-- 向自己发送选择提示，指示玩家选择要特殊召唤的对象卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己或对方的魔法与陷阱区域选择1张符合条件的怪兽卡作为此连锁的对象。
	local g=Duel.SelectTarget(tp,s.sfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,1,nil,e,tp)
	-- 登记③效果的操作信息：将选中的对象卡1张特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ③效果的处理函数：获取发动时指定的对象卡，若仍与连锁关联则将其在自己场上特殊召唤。
function s.spsop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的那1张对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() then
		-- 将该对象卡以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
