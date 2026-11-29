--高嶺の天仙カリン
local s,id,o=GetID()
-- 初始化卡片效果：注册7阶超量召唤手续以及①、②效果
function s.initial_effect(c)
	-- 设置超量召唤条件：7星怪兽×2
	aux.AddXyzProcedure(c,nil,7,2)
	c:EnableReviveLimit()
	-- ①：对方把包含从卡组把怪兽特殊召唤的效果的魔法·陷阱·怪兽的效果发动时，把这张卡1个超量素材取除才能发动。对方抽1张。那之后，那个效果无效并破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DRAW+CATEGORY_DISABLE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.discon)
	e1:SetCost(s.discost)
	e1:SetTarget(s.distg)
	e1:SetOperation(s.disop)
	c:RegisterEffect(e1)
	-- ②：主要阶段2，以自己墓地1只攻击力高于0的7星怪兽为对象才能发动。自己受到那只怪兽的攻击力数值的伤害。那之后，场上的这张卡和作为对象的怪兽回到手卡（此卡回到额外卡组）。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DAMAGE+CATEGORY_TOEXTRA+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.tdcon)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件判断：自身未被战斗破坏，对方发动可被无效的效果且包含从卡组特殊召唤怪兽的处理
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	if ep==tp then return false end
	-- 检查当前连锁中的对方效果是否可以被无效
	if not Duel.IsChainDisablable(ev) then return false end
	local ex1=re:IsHasCategory(CATEGORY_DECK_SPSUMMON)
	-- 获取连锁效果中特殊召唤相关的操作信息，用于判定是否从卡组特殊召唤
	local ex2,g2,gc2,dp2,dv2=Duel.GetOperationInfo(ev,CATEGORY_SPECIAL_SUMMON)
	return ex1 or (ex2 and bit.band(dv2,LOCATION_DECK)==LOCATION_DECK)
end
-- ①效果的发动代价：检查并取除这张卡的1个超量素材
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ①效果的目标检查与信息登记：确认对方可以抽卡，并登记抽卡、效果无效及破坏的操作信息
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方玩家是否能够以效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(1-tp,1) end
	-- 登记让对方抽1张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,1-tp,1)
	-- 登记使对方发动的效果无效的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若对方发动的卡可被破坏且仍与效果相关联，登记将其破坏的操作信息
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ①效果的效果处理：让对方抽1张卡，成功抽卡后间隔处理并使对方效果无效且破坏
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 让对方以效果抽1张卡并判断是否成功抽到1张
	if Duel.Draw(1-tp,1,REASON_EFFECT)==1 then
		-- 中断当前效果，使之后的无效并破坏与抽卡视为不同时处理
		Duel.BreakEffect()
		-- 使对方发动的连锁效果无效，并检查该效果源卡片是否仍与当前连锁相关联
		if Duel.NegateEffect(ev) and re:GetHandler():IsRelateToChain(ev) then
			-- 以效果破坏对方发动的卡片
			Duel.Destroy(eg,REASON_EFFECT)
		end
	end
end
-- ②效果的发动条件判断：检查当前是否处于主要阶段2
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前游戏阶段是否为主要阶段2
	return Duel.GetCurrentPhase()==PHASE_MAIN2
end
-- ②效果的对象过滤条件：攻击力大于0且可以回到手卡的7星怪兽
function s.tdfilter(c)
	return c:IsLevel(7) and c:GetAttack()>0 and c:IsAbleToHand()
end
-- ②效果的取对象及信息登记：检查自身可离场及墓地存在符合条件的7星怪兽，选择1只为对象并登记回手卡与伤害信息
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.tdfilter(chkc) end
	-- 检查自己墓地是否存在满足条件的取对象怪兽，且这张卡自身可以回到手卡（额外卡组）
	if chk==0 then return Duel.IsExistingTarget(s.tdfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) and c:IsAbleToHand() end
	-- 向自己发送「请选择要返回手牌的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 从自己墓地选择1只符合条件的7星怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.tdfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	local tc=g:GetFirst()
	g:AddCard(c)
	-- 登记将这张卡和对象怪兽共2张卡返回手卡（额外卡组）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,2,0,0)
	-- 登记自己受到对象怪兽攻击力数值伤害的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,tc:GetAttack())
end
-- ②效果的效果处理：自己受到对象怪兽攻击力数值的效果伤害，若成功受到伤害且双方仍符合条件则一并返回手卡（额外卡组）
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取②效果所取对象的墓地怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain()
		-- 给予自己对象怪兽攻击力数值的效果伤害，并确认实际伤害不为0
		and Duel.Damage(tp,tc:GetAttack(),REASON_EFFECT)~=0
		-- 检查这张卡仍在场上且与连锁相关联，同时对象怪兽不受王家长眠之谷效果影响
		and c:IsRelateToChain() and c:IsLocation(LOCATION_ONFIELD) and aux.NecroValleyFilter()(tc) then
		local g=Group.FromCards(c,tc)
		-- 将这张卡与对象怪兽以效果返回手卡（超量怪兽会回到额外卡组）
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
