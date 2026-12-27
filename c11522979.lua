--CNo.69 紋章死神カオス・オブ・アームズ
-- 效果：
-- 5星怪兽×4
-- ①：对方怪兽的攻击宣言时才能发动。对方场上的卡全部破坏。
-- ②：这张卡有「No.69 纹章神 盾徽」在作为超量素材的场合，得到以下效果。
-- ●1回合1次，把这张卡1个超量素材取除，以对方场上1只超量怪兽为对象才能发动。直到结束阶段，这张卡的攻击力上升那只怪兽的原本攻击力数值，这张卡得到和那只怪兽的原本的卡名·效果相同的卡名·效果。
function c11522979.initial_effect(c)
	-- 定义超量召唤手续：需要4只5星怪兽作为超量素材
	aux.AddXyzProcedure(c,nil,5,4)
	c:EnableReviveLimit()
	-- ①：对方怪兽的攻击宣言时才能发动。对方场上的卡全部破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(11522979,0))  --"破坏"
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c11522979.descon)
	e1:SetTarget(c11522979.destg)
	e1:SetOperation(c11522979.desop)
	c:RegisterEffect(e1)
	-- ②：这张卡有「No.69 纹章神 盾徽」在作为超量素材的场合，得到以下效果。●1回合1次，把这张卡1个超量素材取除，以对方场上1只超量怪兽为对象才能发动。直到结束阶段，这张卡的攻击力上升那只怪兽的原本攻击力数值，这张卡得到和那只怪兽的原本的卡名·效果相同的卡名·效果。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(11522979,1))  --"获得效果"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c11522979.condition)
	e2:SetCost(c11522979.cost)
	e2:SetTarget(c11522979.target)
	e2:SetOperation(c11522979.operation)
	c:RegisterEffect(e2)
end
-- 登记该卡的「No.」编号为69
aux.xyz_number[11522979]=69
-- 定义①效果的发动条件函数：判定是否为对方怪兽攻击宣言
function c11522979.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前进行攻击宣言的怪兽控制者是否为对方（1-tp）
	return Duel.GetAttacker():IsControler(1-tp)
end
-- 定义①效果的目标函数：确认对方场上存在至少1张卡并登记破坏操作信息
function c11522979.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认对方场上存在至少1张任意卡片
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取对方场上所有卡片组成的卡片组 g
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	-- 设置连锁操作信息：预计以效果破坏卡片组 g 中的全部卡片（数量为 g:GetCount()）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 定义①效果的处理函数：破坏对方场上的全部卡片
function c11522979.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时重新获取对方场上所有卡片组成的卡片组 g
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	-- 以效果原因（REASON_EFFECT）破坏对方场上全部卡片
	Duel.Destroy(g,REASON_EFFECT)
end
-- 定义②效果的获得/发动条件函数：检查这张卡的超量素材中是否包含「No.69 纹章神 盾徽」（卡号 2407234）
function c11522979.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetOverlayGroup():IsExists(Card.IsCode,1,nil,2407234)
end
-- 定义②效果的发动代价函数：检查并取除这张卡的1个超量素材（REASON_COST）
function c11522979.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 定义目标筛选函数：表侧表示的超量怪兽
function c11522979.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ)
end
-- 定义②效果的对象选择函数：以对方场上1只表侧表示超量怪兽为对象
function c11522979.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c11522979.filter(chkc) end
	-- 发动前检查（chk==0）：确认对方怪兽区存在至少1只可成为对象的表侧表示超量怪兽
	if chk==0 then return Duel.IsExistingTarget(c11522979.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向发动玩家发送提示信息：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动玩家选择对方怪兽区1只表侧表示超量怪兽作为连锁对象
	Duel.SelectTarget(tp,c11522979.filter,tp,0,LOCATION_MZONE,1,1,nil)
end
-- 定义②效果的处理函数：直到结束阶段，自身攻击力上升对象怪兽的原本攻击力数值，并复制其原本卡名与效果
function c11522979.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取连锁发动时选定的对象怪兽 tc
	local tc=Duel.GetFirstTarget()
	if c:IsFaceup() and c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		local code=tc:GetOriginalCode()
		local atk=tc:GetBaseAttack()
		if atk<0 then atk=0 end
		-- 直到结束阶段，这张卡得到和那只怪兽的原本的卡名相同的卡名（带 EFFECT_FLAG_CANNOT_DISABLE；按官方 FAQ 14916，效果被无效后已复制的卡名与效果仍保留至结束阶段，此处写法正确）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_CHANGE_CODE)
		e1:SetValue(code)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		-- 直到结束阶段，这张卡的攻击力上升那只怪兽的原本攻击力数值（[真缺陷 / YGO401] 第79行 SetReset 缺少 +RESET_DISABLE，技能抽取中途离场等临时无效结束后加攻会错误回弹）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetValue(atk)
		-- [真缺陷 / YGO401] 仅作用于自身的攻击力上升效果 e2（owner==handler）未在 SetReset 中包含 RESET_DISABLE。按官方 FAQ 14916（明确点名「CNo.69 纹章死神 沌徽」）与 FAQ 18191，自身效果被无效（如无限泡影/效果遮蒙者/技能抽取）时，复制的卡名与效果保留至结束阶段，但上升的攻击力必须失去适用且在临时无效结束后不得恢复；缺少 RESET_DISABLE 会导致技能抽取中途离场等场景下加攻错误回弹，应改为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END。
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e2)
		c:CopyEffect(code,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,1)
	end
end
