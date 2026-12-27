--No.1 インフェクション・バアル・ゼブル
-- 效果：
-- 8星怪兽×2只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡超量召唤的场合才能发动。把对方的额外卡组确认，那之内的1张送去墓地。
-- ②：把这张卡1个超量素材取除，以对方场上1张卡为对象才能发动。那张卡破坏。这个效果把表侧表示怪兽破坏的场合，再给与对方那个攻击力一半数值的伤害。
-- ③：自己准备阶段才能发动。把对方墓地1张卡作为这张卡的超量素材。
local s,id,o=GetID()
-- 初始化注册「No.1 感染蝇王 巴力·西卜」的超量召唤手续及③准备阶段吸素材(e1)、①超量召唤堆对方额外(e2)、②取除素材炸卡烧血(e3)三个效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置超量召唤手续：以2只以上(最多99只)8星怪兽为超量素材
	aux.AddXyzProcedure(c,nil,8,2,nil,nil,99)
	-- ③：自己准备阶段才能发动。把对方墓地1张卡作为这张卡的超量素材。（注：atop中Duel.Overlay缺少IsCanOverlay校验）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(s.atcon)
	e1:SetTarget(s.attg)
	e1:SetOperation(s.atop)
	c:RegisterEffect(e1)
	-- ①：这张卡超量召唤的场合才能发动。把对方的额外卡组确认，那之内的1张送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,id)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCondition(s.tgcon)
	e2:SetTarget(s.tgtg)
	e2:SetOperation(s.tgop)
	c:RegisterEffect(e2)
	-- ②：把这张卡1个超量素材取除，以对方场上1张卡为对象才能发动。那张卡破坏。这个效果把表侧表示怪兽破坏的场合，再给与对方那个攻击力一半数值的伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCost(s.descost)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- 标记该卡的「No.」编号为1
aux.xyz_number[id]=1
-- ③发动条件：当前回合玩家是效果发动方tp
function s.atcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家是否为tp
	return Duel.GetTurnPlayer()==tp
end
-- ③发动前检查与操作信息设置：检查对方墓地是否有卡并上报CATEGORY_LEAVE_GRAVE
function s.attg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方墓地的全部卡片组
	local g=Duel.GetFieldGroup(tp,0,LOCATION_GRAVE)
	if chk==0 then return #g>0 end
	-- 设置操作信息：涉及离开墓地(CATEGORY_LEAVE_GRAVE)的卡片组g共1张
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- ③效果处理：确认自身仍与效果关联、检查王家长眠之谷效果后，从对方墓地选1张卡作为自身超量素材（缺陷：未过滤Card.IsCanOverlay）
function s.atop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 向tp发送选择提示消息：请选择要作为超量素材的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	-- 获取对方墓地的全部卡片组
	local g=Duel.GetFieldGroup(tp,0,LOCATION_GRAVE)
	-- 检查王家长眠之谷(EFFECT_NECRO_VALLEY)是否无效本次墓地操作，若无效则直接返回
	if aux.NecroValleyNegateCheck(g) then return end
	local tg=g:Select(tp,1,1,nil)
	if #tg>0 then
		-- 将选中的卡tg叠放为自身c的超量素材；【缺陷/YGO322】缺少Card.IsCanOverlay()校验（ocgcore card::is_capable_overlay对非场上卡会检查STATUS_FORBIDDEN），对方墓地存在禁止卡等不可叠放卡时仍可能被非法叠放
		Duel.Overlay(c,tg)
	end
end
-- ①发动条件：这张卡是以超量召唤(SUMMON_TYPE_XYZ)方式特殊召唤的
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
-- ①发动前检查与操作信息设置：检查对方额外卡组是否存在可送去墓地的卡并上报CATEGORY_TOGRAVE
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方额外卡组中所有可送去墓地的卡
	local g=Duel.GetMatchingGroup(Card.IsAbleToGrave,tp,0,LOCATION_EXTRA,nil)
	if chk==0 then return #g>0 end
	-- 设置操作信息：预计从对方额外卡组送去墓地(CATEGORY_TOGRAVE)1张卡
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
end
-- ①效果处理：确认对方额外卡组、选1张送去墓地并洗切对方额外卡组
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方额外卡组的全部卡片组
	local g=Duel.GetFieldGroup(tp,0,LOCATION_EXTRA)
	if #g==0 then return end
	-- 向tp公开确认对方额外卡组的所有卡
	Duel.ConfirmCards(tp,g,true)
	-- 向tp发送选择提示消息：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local sg=g:FilterSelect(tp,Card.IsAbleToGrave,1,1,nil)
	-- 将选中的1张卡sg以效果原因(REASON_EFFECT)送去墓地
	Duel.SendtoGrave(sg,REASON_EFFECT)
	-- 洗切对方(1-tp)的额外卡组
	Duel.ShuffleExtra(1-tp)
end
-- ②发动代价：检查并取除这张卡的1个超量素材
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
	c:RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②取对象校验、发动前检查与操作信息设置：选择对方场上1张卡为对象并上报破坏与伤害信息（额外缺陷：第95行if tc:IsFaceup() then tc:GetAttack() end漏写atk=赋值，导致atk恒为0，SetOperationInfo上报的伤害值永远为0）
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
	-- 发动前检查：确认对方场上是否存在至少1张可作为对象的卡
	if chk==0 then return Duel.IsExistingTarget(nil,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向tp发送选择提示消息：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让tp选择对方场上1张卡作为对象并取出首张卡
	local tc=Duel.SelectTarget(tp,nil,tp,0,LOCATION_ONFIELD,1,1,nil):GetFirst()
	-- 设置操作信息：将对象卡tc破坏(CATEGORY_DESTROY)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
	if tc:IsLocation(LOCATION_MZONE) then
		local atk=0
		if tc:IsFaceup() then tc:GetAttack() end
		-- 设置操作信息：预计给与对方(1-tp)攻击力一半数值的伤害(CATEGORY_DAMAGE)（缺陷：因第95行漏写atk=，此处atk//2恒为0）
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,atk//2)
	end
end
-- ②效果处理：破坏对象卡，若为怪兽区表侧表示怪兽且攻击力大于0，则中断效果后给与对方其攻击力一半的伤害
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对方场上对象卡
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local atk=0
	if tc:IsFaceup() then atk=tc:GetAttack() end
	-- 判断对象卡是否被成功破坏、破坏前是否在怪兽区且原攻击力大于0
	if Duel.Destroy(tc,REASON_EFFECT)>0 and tc:IsPreviousLocation(LOCATION_MZONE) and atk>0 then
		-- 中断当前效果，使破坏与后续伤害视为不同时处理
		Duel.BreakEffect()
		-- 以效果原因(REASON_EFFECT)给与对方(1-tp)破坏怪兽攻击力一半(整除)的伤害
		Duel.Damage(1-tp,atk//2,REASON_EFFECT)
	end
end
