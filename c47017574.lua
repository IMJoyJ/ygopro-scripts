--CNo.92 偽骸虚龍 Heart－eartH Chaos Dragon
-- 效果：
-- 10星怪兽×4
-- ①：这张卡不会被战斗破坏。
-- ②：自己怪兽给与对方战斗伤害的场合发动。自己基本分回复那个数值。
-- ③：这张卡有「No.92 伪骸神龙 心地心龙」在作为超量素材的场合，得到以下效果。
-- ●1回合1次，把这张卡1个超量素材取除才能发动。对方场上的全部表侧表示的卡的效果直到回合结束时无效化。这个效果的发动和效果不会被无效化。
function c47017574.initial_effect(c)
	-- 10星怪兽×4（注册超量召唤手续：4只10星怪兽作为超量素材）
	aux.AddXyzProcedure(c,nil,10,4)
	c:EnableReviveLimit()
	-- ①：这张卡不会被战斗破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- ②：自己怪兽给与对方战斗伤害的场合发动。自己基本分回复那个数值。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(47017574,0))  --"LP回复"
	e2:SetCategory(CATEGORY_RECOVER)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_BATTLE_DAMAGE)
	e2:SetCondition(c47017574.reccon)
	e2:SetTarget(c47017574.rectg)
	e2:SetOperation(c47017574.recop)
	c:RegisterEffect(e2)
	-- ③：这张卡有「No.92 伪骸神龙 心地心龙」在作为超量素材的场合，得到以下效果。●1回合1次，把这张卡1个超量素材取除才能发动。对方场上的全部表侧表示的卡的效果直到回合结束时无效化。这个效果的发动和效果不会被无效化。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(47017574,1))  --"效果无效"
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CANNOT_INACTIVATE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CAN_FORBIDDEN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c47017574.discon)
	e3:SetCost(c47017574.discost)
	e3:SetTarget(c47017574.distg)
	e3:SetOperation(c47017574.disop)
	c:RegisterEffect(e3)
end
-- 标记本卡的「No.」编号为92（供编号相关字段/效果判定使用）
aux.xyz_number[47017574]=92
-- ②效果发动条件函数：受伤害方ep为对方，且造成战斗伤害的己方怪兽控制者为自己tp
function c47017574.reccon(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp and eg:GetFirst():IsControler(tp)
end
-- ②效果操作信息函数：将回复对象玩家设为tp、回复值设为本次战斗伤害ev，并登记回复LP操作信息
function c47017574.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为己方tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为战斗伤害数值ev
	Duel.SetTargetParam(ev)
	-- 设置当前连锁的基本分回复操作信息（玩家tp预计回复ev）
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,ev)
end
-- ②效果处理函数：读取对象玩家与伤害参数并使自己基本分回复对应数值
function c47017574.recop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出对象玩家p与参数d（战斗伤害值）
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p因效果原因回复d点基本分
	Duel.Recover(p,d,REASON_EFFECT)
end
-- ③效果发动条件函数：检查本卡的超量素材中是否存在卡号97403510（No.92 伪骸神龙 心地心龙）
function c47017574.discon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetOverlayGroup():IsExists(Card.IsCode,1,nil,97403510)
end
-- ③效果代价函数：检查并取除本卡1个超量素材作为发动代价
function c47017574.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ③效果目标检查函数：发动前检查对方场上是否存在至少1张可被无效化的表侧表示的卡（aux.NegateAnyFilter）
function c47017574.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 确认对方场上存在至少1张符合aux.NegateAnyFilter的卡
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,1,nil) end
end
-- ③效果处理函数：遍历对方场上所有符合aux.NegateAnyFilter的表侧表示卡，直到回合结束时附加EFFECT_DISABLE、EFFECT_DISABLE_EFFECT（及陷阱怪兽的EFFECT_DISABLE_TRAPMONSTER）；【注意】e2缺少SetValue(RESET_TURN_SET)
function c47017574.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方场上全部符合aux.NegateAnyFilter的表侧表示卡片组g
	local g=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil)
	local tc=g:GetFirst()
	while tc do
		-- 给对方表侧卡tc附加EFFECT_DISABLE，使其效果直到回合结束时无效（离场/变里侧/回合结束重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 给对方表侧卡tc附加EFFECT_DISABLE_EFFECT，使其已发动/待处理的效果直到回合结束时无效；【注意】缺少SetValue(RESET_TURN_SET)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真缺陷-YGO307】单卡无效化效果e2（EFFECT_DISABLE_EFFECT）缺少e2:SetValue(RESET_TURN_SET)；按YGOPro惯例与重置语义，怪兽在变为里侧表示时若未设置RESET_TURN_SET可能无法正确重置该无效状态，应补充e2:SetValue(RESET_TURN_SET)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			-- 若tc为陷阱怪兽，则额外附加EFFECT_DISABLE_TRAPMONSTER使陷阱怪兽效果无效直到回合结束时
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e3)
		end
		tc=g:GetNext()
	end
end
