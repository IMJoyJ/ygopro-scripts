--悪魔嬢リリス
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：召唤的这张卡的原本攻击力变成1000。
-- ②：把自己场上1只暗属性怪兽解放才能发动。从卡组把3张通常陷阱卡给对方观看，对方从那之中随机选1张。那1张卡在自己场上盖放，剩下的卡回到卡组。这个效果在对方回合也能发动。
function c23898021.initial_effect(c)
	-- ①：召唤的这张卡的原本攻击力变成1000。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_COST)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetOperation(c23898021.regop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：把自己场上1只暗属性怪兽解放才能发动。从卡组把3张通常陷阱卡给对方观看，对方从那之中随机选1张。那1张卡在自己场上盖放，剩下的卡回到卡组。这个效果在对方回合也能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,23898021)
	e2:SetCost(c23898021.thcost)
	e2:SetTarget(c23898021.thtg)
	e2:SetOperation(c23898021.thop)
	c:RegisterEffect(e2)
end
-- 在通常召唤的代价时机为这张卡注册一个不可被无效的持续效果，将原本攻击力设为1000，离场或变为里侧表示或效果无效时重置（不含重新上场重置）
function c23898021.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 原本攻击力变成1000。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SET_BASE_ATTACK)
	e1:SetValue(1000)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD+RESET_DISABLE)
	c:RegisterEffect(e1)
end
-- ②效果的发动代价：确认并解放自己场上1只暗属性怪兽
function c23898021.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己场上存在至少1只可解放的暗属性怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsAttribute,1,nil,ATTRIBUTE_DARK) end
	-- 让玩家从自己场上选择1只暗属性怪兽
	local g=Duel.SelectReleaseGroup(tp,Card.IsAttribute,1,1,nil,ATTRIBUTE_DARK)
	-- 将选中的怪兽作为发动代价（REASON_COST）解放
	Duel.Release(g,REASON_COST)
end
-- 过滤条件：筛选当前类型为通常陷阱（严格等于TYPE_TRAP）且可以盖放的卡
function c23898021.thfilter(c)
	return c:GetType()==TYPE_TRAP and c:IsSSetable()
end
-- ②效果的目标检查：检查自己魔陷区有空位且卡组存在至少3张符合条件的可盖放通常陷阱卡
function c23898021.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己魔法与陷阱区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动条件检查：确认自己卡组中存在至少3张可盖放的通常陷阱卡
		and Duel.IsExistingMatchingCard(c23898021.thfilter,tp,LOCATION_DECK,0,3,nil) end
	-- [脚本缺陷/YGO316] 此处误声明了 CATEGORY_TOHAND + LOCATION_DECK（疑似从检索模板复制粘贴未清理）。本效果实际是从卡组盖放陷阱卡（e2 的 SetCategory 为 CATEGORY_SSET，thop 调用 Duel.SSet），并非加入手卡；错误声明会导致读取 CATEGORY_TOHAND 的效果或判定误触发，应删除该误写并视需要改为与盖放相符的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理：从卡组取得满足条件的通常陷阱卡，选择3张给对方确认后由对方随机选1张，洗切卡组（其余卡回到卡组），并将选中的那1张盖放到自己场上
function c23898021.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 从自己卡组获取所有可盖放的通常陷阱卡组成卡片组 g
	local g=Duel.GetMatchingGroup(c23898021.thfilter,tp,LOCATION_DECK,0,nil)
	if g:GetCount()>=3 then
		-- 向自己玩家发送提示：请选择要盖放的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
		local sg=g:Select(tp,3,3,nil)
		-- 将选出的3张通常陷阱卡展示给对方确认
		Duel.ConfirmCards(1-tp,sg)
		-- 向对方玩家发送提示：请选择要盖放的卡
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SET)  --"请选择要盖放的卡"
		local tg=sg:RandomSelect(1-tp,1)
		-- 洗切自己的卡组（使未被选中的卡回到卡组并随机排列）
		Duel.ShuffleDeck(tp)
		-- 将对方随机选中的1张通常陷阱卡盖放到自己的魔法与陷阱区域（ignore_field=false）
		Duel.SSet(tp,tg,tp,false)
	end
end
