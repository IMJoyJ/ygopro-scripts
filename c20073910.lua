--天照大神
-- 效果：
-- 这张卡不能召唤·特殊召唤。
-- ①：里侧表示的这只怪兽为对象的魔法·陷阱·怪兽的效果由对方发动时，把这张卡变成表侧守备表示才能发动。自己从卡组抽1张。
-- ②：这张卡反转的场合发动。这张卡以外的场上的卡全部除外。
-- ③：这张卡反转的回合的结束阶段发动。这张卡回到持有者手卡。
function c20073910.initial_effect(c)
	-- 为该卡添加灵魂怪兽的通用回手效果（反转的回合的结束阶段回到持有者手卡）
	aux.EnableSpiritReturn(c,EVENT_FLIP)
	-- 这张卡不能召唤
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_SUMMON)
	c:RegisterEffect(e1)
	-- ·特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设置特殊召唤条件值为永远返回false（禁止任何方式的特殊召唤）
	e2:SetValue(aux.FALSE)
	c:RegisterEffect(e2)
	-- ①：里侧表示的这只怪兽为对象的魔法·陷阱·怪兽的效果由对方发动时，把这张卡变成表侧守备表示才能发动。自己从卡组抽1张。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c20073910.condition)
	e3:SetCost(c20073910.cost)
	e3:SetTarget(c20073910.target)
	e3:SetOperation(c20073910.operation)
	c:RegisterEffect(e3)
	-- ②：这张卡反转的场合发动。这张卡以外的场上的卡全部除外。（缺陷：e4:SetCategory 误写为 CATEGORY_TOHAND，漏掉了实际执行的 CATEGORY_REMOVE）
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_FLIP)
	e4:SetTarget(c20073910.thtg)
	e4:SetOperation(c20073910.thop)
	c:RegisterEffect(e4)
end
-- ①效果发动条件：对方发动了取对象效果，且对象中包含里侧表示的这张卡
function c20073910.condition(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取触发连锁的效果所指定的全部对象卡片组
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return tg and tg:IsContains(e:GetHandler()) and e:GetHandler():IsFacedown()
end
-- ①效果发动代价：将里侧表示的这张卡变为表侧守备表示
function c20073910.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将这张卡的表示形式变更为表侧守备表示
	Duel.ChangePosition(e:GetHandler(),POS_FACEUP_DEFENSE)
end
-- ①效果目标与合法性检查：确认自己可以抽1张卡，并设置抽卡对象玩家、数量与操作信息
function c20073910.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家是否可以因效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 设置当前连锁的对象玩家为自己
	Duel.SetTargetPlayer(tp)
	-- 设置当前连锁的对象参数（抽卡数量）为1
	Duel.SetTargetParam(1)
	-- 设置操作信息：预计让自己抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果处理：让目标玩家按指定数量抽卡
function c20073910.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁设置的对象玩家与抽卡数量参数
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家tp以效果原因抽1张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
-- ②效果目标检查与信息设置：获取场上除这张卡以外可除外的全部卡并设置除外操作信息
function c20073910.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取双方场上除这张卡以外所有可被除外的卡
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,e:GetHandler())
	-- 设置操作信息：预计将场上除这张卡以外的卡全部除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,g:GetCount(),0,0)
end
-- ②效果处理：将场上除这张卡以外的所有可除外的卡表侧表示除外（注：e4 的 SetCategory 误设为 CATEGORY_TOHAND 而非 CATEGORY_REMOVE）
function c20073910.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方场上除这张卡以外（若仍在场上且与本效果关联）的所有可被除外的卡
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,aux.ExceptThisCard(e))
	-- 【真实脚本缺陷/YGO402】此处执行 Duel.Remove 将场上其他卡全部除外，thtg 也正确设置了 CATEGORY_REMOVE 的操作信息，但 e4:SetCategory 却误写为 CATEGORY_TOHAND（漏标 CATEGORY_REMOVE）；会导致依赖效果 Category 判定除外或回手的引擎逻辑/其他卡效果/AI 出现误判（应改为 CATEGORY_REMOVE）
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end
