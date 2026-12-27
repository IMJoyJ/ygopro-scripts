--ダイナミスト・チャージ
-- 效果：
-- 「雾动机龙充能」在1回合只能发动1张。
-- ①：作为这张卡的发动时的效果处理，从卡组把1只「雾动机龙」怪兽加入手卡。
-- ②：1回合1次，「雾动机龙」卡从场上表侧表示加入自己的额外卡组的场合发动。那1张卡加入手卡。
function c77116346.initial_effect(c)
	-- 「雾动机龙充能」在1回合只能发动1张。①：作为这张卡的发动时的效果处理，从卡组把1只「雾动机龙」怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,77116346+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c77116346.target)
	e1:SetOperation(c77116346.activate)
	c:RegisterEffect(e1)
	-- ②：1回合1次，「雾动机龙」卡从场上表侧表示加入自己的额外卡组的场合发动。那1张卡加入手卡。【脚本缺陷/YGO402】效果e2漏写e2:SetCategory(CATEGORY_TOHAND)，尽管thtg已设置CATEGORY_TOHAND的SetOperationInfo，但缺失SetCategory会导致依赖静态分类的判定无法识别回收手卡效果
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_TO_DECK)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c77116346.thcon)
	e2:SetTarget(c77116346.thtg)
	e2:SetOperation(c77116346.thop)
	c:RegisterEffect(e2)
end
-- 定义检索筛选函数：卡名带有「雾动机龙」（0xd8）的怪兽卡且可以加入手卡
function c77116346.filter(c)
	return c:IsSetCard(0xd8) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 定义发动时的检查与信息登记函数：确认卡组有可检索的「雾动机龙」怪兽并登记操作信息
function c77116346.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己卡组中是否存在满足条件的「雾动机龙」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c77116346.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记操作信息，预计从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 定义发动时的效果处理函数：从卡组选1只「雾动机龙」怪兽加入手卡并给对方确认
function c77116346.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 提示自己选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己从卡组选择1只满足条件的「雾动机龙」怪兽
	local g=Duel.SelectMatchingCard(tp,c77116346.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的「雾动机龙」怪兽以效果原因加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方展示加入手卡的卡片
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 定义回收筛选函数：表侧表示、当前控制者为自己、位于额外卡组、卡名带有「雾动机龙」（0xd8）且之前位于场上的卡
function c77116346.thfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_EXTRA) and c:IsSetCard(0xd8)
		and c:IsPreviousLocation(LOCATION_ONFIELD)
end
-- 定义触发条件函数：事件组eg中存在满足从场上表侧加入自己额外卡组的「雾动机龙」卡
function c77116346.thcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c77116346.thfilter,1,nil,tp)
end
-- 定义触发效果的发动处理函数：允许必发发动，筛选符合条件的卡并设置为连锁对象及登记回手操作信息
function c77116346.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local g=eg:Filter(c77116346.thfilter,nil,tp)
	-- 将筛选出的卡片组g设置为当前连锁的对象（广义对象，供处理时判定联系）
	Duel.SetTargetCard(g)
	-- 登记操作信息，表示预计从g中把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 定义触发效果的处理函数：筛选仍与效果保持联系的对象卡，从中选1张加入手卡并给对方确认
function c77116346.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 从连锁对象中筛选出仍与本效果保持联系的卡组成卡片组g
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 提示自己选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	local rg=g:Select(tp,1,1,nil)
	if rg:GetCount()>0 then
		-- 将选中的1张卡以效果原因加入持有者手卡。【脚本缺陷/YGO402】此处调用Duel.SendtoHand且thtg已设SetOperationInfo(0,CATEGORY_TOHAND,...)，但效果e2未设置e2:SetCategory(CATEGORY_TOHAND)，漏标分类可能导致依赖SetCategory判定的效果或工具无法识别e2为回手卡效果，应在e2初始化时补写e2:SetCategory(CATEGORY_TOHAND)
		Duel.SendtoHand(rg,nil,REASON_EFFECT)
		-- 向对方展示加入手卡的卡片
		Duel.ConfirmCards(1-tp,rg)
	end
end
