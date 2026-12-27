--白のヴェール
-- 效果：
-- ①：装备怪兽进行战斗的场合，对方直到伤害步骤结束时魔法·陷阱卡不能发动。
-- ②：装备怪兽进行战斗的攻击宣言时发动。对方场上的表侧表示的魔法·陷阱卡的效果直到伤害步骤结束时无效化。
-- ③：装备怪兽战斗破坏对方怪兽时才能发动。对方场上的魔法·陷阱卡全部破坏。
-- ④：魔法与陷阱区域的表侧表示的这张卡从场上离开时自己受到3000伤害。
function c49306994.initial_effect(c)
	-- 发动这张卡并指定装备对象（对应卡文“白之衣”装备魔法卡的基本发动与装备流程，将表侧表示怪兽作为对象并把这张卡装备给它）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c49306994.target)
	e1:SetOperation(c49306994.operation)
	c:RegisterEffect(e1)
	-- 设置装备对象限制为任意表侧表示怪兽（SetValue(1)表示双方场上的表侧表示怪兽均可装备，注：此宽松限制与③效果未校验控制者配合时会引发YGO398误触发缺陷）
	local e2=Effect.CreateEffect(c)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ①：装备怪兽进行战斗的场合，对方直到伤害步骤结束时魔法·陷阱卡不能发动。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EFFECT_CANNOT_ACTIVATE)
	e3:SetTargetRange(0,1)
	e3:SetValue(c49306994.aclimit)
	e3:SetCondition(c49306994.actcon)
	c:RegisterEffect(e3)
	-- ②：装备怪兽进行战斗的攻击宣言时发动。对方场上的表侧表示的魔法·陷阱卡的效果直到伤害步骤结束时无效化。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCode(EVENT_ATTACK_ANNOUNCE)
	e4:SetCondition(c49306994.discon)
	e4:SetOperation(c49306994.disop)
	c:RegisterEffect(e4)
	-- ③：装备怪兽战斗破坏对方怪兽时才能发动。对方场上的魔法·陷阱卡全部破坏。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(49306994,0))
	e5:SetCategory(CATEGORY_DESTROY)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_BATTLE_DESTROYING)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCondition(c49306994.descon)
	e5:SetTarget(c49306994.destg)
	e5:SetOperation(c49306994.desop)
	c:RegisterEffect(e5)
	-- ④前置检测：在魔法与陷阱区域的表侧表示的这张卡从场上离开前记录其是否被无效，以配合“从场上离开时自己受到3000伤害”的判定
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e6:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e6:SetCode(EVENT_LEAVE_FIELD_P)
	e6:SetOperation(c49306994.checkop)
	c:RegisterEffect(e6)
	-- ④：魔法与陷阱区域的表侧表示的这张卡从场上离开时自己受到3000伤害。
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e7:SetCode(EVENT_LEAVE_FIELD)
	e7:SetLabelObject(e6)
	e7:SetOperation(c49306994.leave)
	c:RegisterEffect(e7)
end
-- 发动时的对象检查与选择：确认场上存在至少1只表侧表示怪兽，并选择其中1只作为装备对象，设置装备操作信息
function c49306994.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动条件校验：检查双方场上怪兽区是否存在至少1只表侧表示的怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向自己玩家发送提示消息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让自己在双方场上怪兽区选择1只表侧表示怪兽作为连锁对象
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置当前连锁的操作信息：将这张卡本身作为CATEGORY_EQUIP的处理对象（数量1）
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 发动时的效果处理：获取所选对象卡，若这张卡和对象卡均与效果保持联系且对象仍为表侧表示，则将这张卡装备给对象怪兽
function c49306994.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第一个对象怪兽
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 把这张卡作为自己的装备卡装备给所选怪兽tc
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- 封锁条件函数：限制对方不能发动包含EFFECT_TYPE_ACTIVATE类型的效果（即魔法·陷阱卡的发动）
function c49306994.aclimit(e,re,tp)
	return re:IsHasType(EFFECT_TYPE_ACTIVATE)
end
-- 封锁生效条件函数：获取装备怪兽tc，当攻击怪兽或被攻击怪兽等于tc时适用封锁（注：第79行tc未判空，见YGO330防御性提示）
function c49306994.actcon(e)
	local tc=e:GetHandler():GetEquipTarget()
	-- 判断攻击怪兽或被攻击怪兽是否为装备怪兽tc；【YGO330提示】tc来自GetEquipTarget()且未判空，直接攻击且无装备对象时两侧均为nil会导致nil==nil恒为true，纯装备魔法正常场景下不会出现，但建议防御性改为tc and (Duel.GetAttacker()==tc or Duel.GetAttackTarget()==tc)
	return Duel.GetAttacker()==tc or Duel.GetAttackTarget()==tc
end
-- ②效果发动条件函数：获取装备怪兽tc，在攻击宣言时判断攻击怪兽或被攻击怪兽是否为tc（注：第83行tc未判空，见YGO330防御性提示）
function c49306994.discon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetEquipTarget()
	-- 判断攻击怪兽或被攻击怪兽是否为装备怪兽tc；【YGO330提示】tc来自GetEquipTarget()且未判空，直接攻击且无装备对象时两侧均为nil会导致nil==nil恒为true，纯装备魔法正常场景下不会出现，但建议防御性改为tc and (Duel.GetAttacker()==tc or Duel.GetAttackTarget()==tc)
	return Duel.GetAttacker()==tc or Duel.GetAttackTarget()==tc
end
-- 无效对象筛选函数：筛选可以被无效化且属于魔法·陷阱卡的卡片（含陷阱怪兽）
function c49306994.disfilter(c)
	-- 判断卡片c是否满足aux.NegateAnyFilter且卡片类型为魔法或陷阱
	return aux.NegateAnyFilter(c) and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- ②效果处理函数：获取对方场上所有可无效的表侧魔法·陷阱卡，遍历并为每张卡施加直到伤害步骤结束时的效果无效（若为陷阱怪兽则额外施加陷阱怪兽无效）
function c49306994.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方场上满足disfilter（可无效的魔法·陷阱卡）的所有卡片组，排除这张卡本身c
	local g=Duel.GetMatchingGroup(c49306994.disfilter,tp,0,LOCATION_ONFIELD,c)
	local tc=g:GetFirst()
	while tc do
		-- 对方场上的表侧表示的魔法·陷阱卡的效果直到伤害步骤结束时无效化（施加EFFECT_DISABLE禁用永续/本身效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
		tc:RegisterEffect(e1)
		-- 对方场上的表侧表示的魔法·陷阱卡的效果直到伤害步骤结束时无效化（施加EFFECT_DISABLE_EFFECT禁用发动效果）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			-- 对方场上的表侧表示的魔法·陷阱卡的效果直到伤害步骤结束时无效化（对陷阱怪兽额外施加EFFECT_DISABLE_TRAPMONSTER）
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
			tc:RegisterEffect(e3)
		end
		tc=g:GetNext()
	end
end
-- ③效果发动条件函数：判断引发战斗破坏事件的怪兽是否为这张卡的装备怪兽
function c49306994.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实脚本缺陷/YGO398】此处仅检查GetEquipTarget()==eg:GetFirst()，未校验被破坏怪兽或装备怪兽的控制者；由于e2的EFFECT_EQUIP_LIMIT设为1（可装备给双方怪兽），若装备给对方怪兽或控制权转移后装备怪兽战斗破坏了己方怪兽，也会违背卡文「战斗破坏对方怪兽」而误触发③效果。应补充控制者校验（如ec:IsControler(tp)或ec:GetBattleTarget():IsPreviousControler(1-tp)）
	return e:GetHandler():GetEquipTarget()==eg:GetFirst()
end
-- 破坏对象筛选函数：判断卡片c是否为魔法或陷阱卡
function c49306994.filter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- ③效果对象检查与信息设置：确认对方场上有魔法·陷阱卡，获取全部对方魔陷并登记CATEGORY_DESTROY操作信息
function c49306994.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件校验：检查对方场上是否存在至少1张魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(c49306994.filter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取对方场上全部魔法·陷阱卡组成卡片组sg
	local sg=Duel.GetMatchingGroup(c49306994.filter,tp,0,LOCATION_ONFIELD,nil)
	-- 设置当前连锁的CATEGORY_DESTROY操作信息，目标为sg，数量为sg的数量
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- ③效果处理函数：获取对方场上全部魔法·陷阱卡并以效果破坏
function c49306994.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方场上全部魔法·陷阱卡组成卡片组sg
	local sg=Duel.GetMatchingGroup(c49306994.filter,tp,0,LOCATION_ONFIELD,nil)
	-- 以REASON_EFFECT将对方场上全部魔法·陷阱卡破坏
	Duel.Destroy(sg,REASON_EFFECT)
end
-- ④离场前状态记录函数：在离场前判断这张卡是否处于被无效状态，并将标记写入Label（1=跳过伤害，0=造成伤害）
function c49306994.checkop(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实脚本缺陷/YGO397】该EVENT_LEAVE_FIELD_P效果在initial_effect中注册，仅检查e:GetHandler():IsDisabled()而未校验STATUS_EFFECT_ENABLED；若这张卡在自身发动连锁处理前（尚未正式生效）即被破坏离场，此时IsDisabled()为false但STATUS_EFFECT_ENABLED也为false，会将Label误设为0并错误触发离场3000伤害。应改为e:GetHandler():IsDisabled() or not e:GetHandler():IsStatus(STATUS_EFFECT_ENABLED)
	if e:GetHandler():IsDisabled() then
		e:SetLabel(1)
	else e:SetLabel(0) end
end
-- ④离场后处理函数：若离场前标记Label为0且这张卡此前由自己控制、处于魔法与陷阱区且为表侧表示，则对自己造成3000点效果伤害
function c49306994.leave(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if e:GetLabelObject():GetLabel()==0 and c:IsPreviousControler(tp)
		and c:IsPreviousLocation(LOCATION_SZONE) and c:IsPreviousPosition(POS_FACEUP) then
		-- 给予自己玩家3000点效果伤害（REASON_EFFECT）
		Duel.Damage(tp,3000,REASON_EFFECT)
	end
end
