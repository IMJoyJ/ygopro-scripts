--No.69 紋章神コート・オブ・アームズ
-- 效果：
-- 4星怪兽×3
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡特殊召唤的场合发动。这张卡以外的场上的全部超量怪兽的效果无效化。
-- ②：以场上1只其他的超量怪兽为对象才能发动。这张卡直到结束阶段得到和那只怪兽的原本的卡名·效果相同的卡名·效果。
function c2407234.initial_effect(c)
	-- 4星怪兽×3（为这张卡添加超量召唤手续：使用3只4星怪兽叠放）
	aux.AddXyzProcedure(c,nil,4,3)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤的场合发动。这张卡以外的场上的全部超量怪兽的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(2407234,0))  --"效果无效"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetOperation(c2407234.negop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：以场上1只其他的超量怪兽为对象才能发动。这张卡直到结束阶段得到和那只怪兽的原本的卡名·效果相同的卡名·效果。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(2407234,1))  --"获得效果"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,2407234)
	e2:SetTarget(c2407234.target)
	e2:SetOperation(c2407234.operation)
	c:RegisterEffect(e2)
end
-- 登记这张卡的「No.」怪兽编号为 69
aux.xyz_number[2407234]=69
-- 过滤条件：筛选表侧表示未被无效的效果怪兽且为超量怪兽
function c2407234.negfilter(c)
	-- 检查卡片 c 是否满足 aux.NegateMonsterFilter 且为超量怪兽（TYPE_XYZ）
	return aux.NegateMonsterFilter(c) and c:IsType(TYPE_XYZ)
end
-- ①效果的处理：获取场上除自身外所有可被无效的超量怪兽，逐一附加 EFFECT_DISABLE 与 EFFECT_DISABLE_EFFECT 使其效果无效化
function c2407234.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取双方怪兽区除这张卡以外的所有表侧表示可被无效的超量怪兽组成卡片组 g
	local g=Duel.GetMatchingGroup(c2407234.negfilter,tp,LOCATION_MZONE,LOCATION_MZONE,aux.ExceptThisCard(e))
	local tc=g:GetFirst()
	while tc do
		-- 为目标超量怪兽 tc 附加单卡永续效果 EFFECT_DISABLE，使其在场上存在期间效果无效化（离场或里侧表示时重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 为目标超量怪兽 tc 附加单卡效果 EFFECT_DISABLE_EFFECT，使其发动的效果无效化（缺少 SetValue(RESET_TURN_SET)，存在缺陷）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- [脚本缺陷/YGO307] 单卡无效化效果 e2（EFFECT_DISABLE_EFFECT）缺少 e2:SetValue(RESET_TURN_SET)。经查 ocgcore processor.cpp（第2067、4115行），引擎创建 EFFECT_DISABLE_CHAIN 时使用 RESET_EVENT | deffect->get_value() 作为重置标志；缺少 SetValue(RESET_TURN_SET) 会导致 deffect->get_value() 为0，怪兽发动效果后若被变为里侧表示，已挂载的 EFFECT_DISABLE_CHAIN 不会重置而错误地继续无效该连锁效果。应补充 e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
end
-- 过滤条件：筛选表侧表示的超量怪兽
function c2407234.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ)
end
-- ②效果的目标检查与取对象：确认场上存在除这张卡以外的表侧表示超量怪兽，并选择1只作为对象
function c2407234.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c2407234.filter(chkc) and chkc~=e:GetHandler() end
	-- 发动条件检查：确认双方怪兽区存在至少1只除这张卡以外的表侧表示超量怪兽
	if chk==0 then return Duel.IsExistingTarget(c2407234.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) end
	-- 向自己玩家发送提示：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从双方怪兽区选择1只除这张卡以外的表侧表示超量怪兽作为本次连锁的对象
	Duel.SelectTarget(tp,c2407234.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,e:GetHandler())
end
-- ②效果的处理：若自身和对象均表侧表示且与效果有联系，则直到结束阶段将自身卡名改为对象的原本卡名并复制其原本效果
function c2407234.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取②效果发动时选取的当前连锁对象卡 tc
	local tc=Duel.GetFirstTarget()
	if tc and c:IsRelateToEffect(e) and c:IsFaceup() and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		local code=tc:GetOriginalCode()
		-- 这张卡直到结束阶段得到和那只怪兽的原本的卡名·效果相同的卡名·效果。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_CHANGE_CODE)
		e1:SetValue(code)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		c:CopyEffect(code,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,1)
	end
end
