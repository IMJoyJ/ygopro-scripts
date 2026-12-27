--No.26 次元孔路オクトバイパス
-- 效果：
-- 3星怪兽×2
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：自己·对方的战斗阶段开始时，把这张卡1个超量素材取除才能发动。这次战斗阶段中，只能用1只怪兽攻击，那只怪兽的攻击变成直接攻击。
-- ②：怪兽直接攻击给与战斗伤害的伤害步骤结束时发动。那只攻击的怪兽的控制权移给从回合玩家来看的对方。
function c39622156.initial_effect(c)
	-- 为本卡添加超量召唤手续：使用2只3星怪兽作为超量素材进行超量召唤。
	aux.AddXyzProcedure(c,nil,3,2)
	c:EnableReviveLimit()
	-- 「①：自己·对方的战斗阶段开始时，把这张卡1个超量素材取除才能发动。这次战斗阶段中，只能用1只怪兽攻击，那只怪兽的攻击变成直接攻击。」（这个卡名的①的效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(39622156,0))
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_PHASE+PHASE_BATTLE_START)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,39622156)
	e1:SetCost(c39622156.dacost)
	e1:SetOperation(c39622156.daop)
	c:RegisterEffect(e1)
	-- 「②：怪兽直接攻击给与战斗伤害的伤害步骤结束时发动。那只攻击的怪兽的控制权移给从回合玩家来看的对方。」
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(39622156,1))
	e2:SetCategory(CATEGORY_CONTROL)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_BATTLE_DAMAGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c39622156.condition)
	e2:SetOperation(c39622156.operation)
	c:RegisterEffect(e2)
end
-- 记录本卡对应的「No.」怪兽编号为26。
aux.xyz_number[39622156]=26
-- 定义①效果的发动代价：检查并取除这张卡的1个超量素材。
function c39622156.dacost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 定义①效果的处理函数：在本次战斗阶段中注册3类临时场地效果，限制只能用第1只攻击宣言的怪兽攻击，并使双方怪兽忽略成为攻击对象以让该攻击成为直接攻击（e3存在SetProperty被覆盖的真实缺陷，见id=12）。
function c39622156.daop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 实现「这次战斗阶段中，只能用1只怪兽攻击」的限制效果：一旦记录了攻击宣言标记，除该攻击怪兽（按FieldID匹配）外的其余怪兽不能进行攻击宣言。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetCondition(c39622156.atkcon)
	e1:SetTarget(c39622156.atktg)
	e1:SetReset(RESET_PHASE+PHASE_BATTLE)
	-- 将限制其余怪兽攻击宣言的场地效果 `e1` 注册到游戏环境中。
	Duel.RegisterEffect(e1,tp)
	-- 实现攻击宣言监听效果：在本次战斗阶段首次有怪兽进行攻击宣言时，打上标记并把该怪兽的FieldID写入 `e1` 的Label。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetOperation(c39622156.checkop)
	e2:SetLabelObject(e1)
	e2:SetReset(RESET_PHASE+PHASE_BATTLE)
	-- 将监听攻击宣言的永续辅助效果 `e2` 注册到游戏环境中。
	Duel.RegisterEffect(e2,tp)
	-- 实现「那只怪兽的攻击变成直接攻击」的效果：在本次战斗阶段使双方怪兽适用 `EFFECT_IGNORE_BATTLE_TARGET` 从而无法成为攻击对象（第57行覆盖了第55行的 `EFFECT_FLAG_CANNOT_DISABLE`，见id=12）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetCode(EFFECT_IGNORE_BATTLE_TARGET)
	-- 【真实脚本缺陷 / YGO323】第55行刚调用了 `e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)`，此处又调用 `e3:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_IMMUNE)`；ocgcore 中 `SetProperty` 会直接覆盖前值而不会合并，导致 `EFFECT_FLAG_CANNOT_DISABLE` 被覆盖丢失，使该效果失去不能被无效的属性。应合并为单次调用 `e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_IMMUNE)`。
	e3:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetValue(c39622156.imval)
	e3:SetReset(RESET_PHASE+PHASE_BATTLE)
	-- 将使场上怪兽忽略攻击对象判定的场地效果 `e3` 注册到游戏环境中。
	Duel.RegisterEffect(e3,tp)
	local e4=e3:Clone()
	e4:SetProperty(0)
	e4:SetValue(0)
	-- 将用于免疫参照的克隆空效果 `e4` 注册到游戏环境中，配合 `imval` 判断怪兽是否受本效果影响。
	Duel.RegisterEffect(e4,tp)
	e3:SetLabelObject(e4)
end
-- 定义 `e3` 的作用值判断函数：仅对未免疫参照效果 `e4` 的怪兽生效。
function c39622156.imval(e,c)
	return not c:IsImmuneToEffect(e:GetLabelObject())
end
-- 定义 `e1` 的生效条件：当玩家已拥有本卡的攻击宣言标记（即本战斗阶段已有怪兽攻击宣言过）时生效。
function c39622156.atkcon(e)
	-- 检查发动玩家是否存在卡号39622156的FlagEffect标记。
	return Duel.GetFlagEffect(e:GetHandlerPlayer(),39622156)~=0
end
-- 定义 `e1` 的适用对象：所有FieldID不等于已记录攻击怪兽FieldID的怪兽。
function c39622156.atktg(e,c)
	return c:GetFieldID()~=e:GetLabel()
end
-- 定义 `e2` 的监听处理函数：在本次战斗阶段首次攻击宣言时，记录该攻击怪兽的FieldID并给发动玩家登记FlagEffect。
function c39622156.checkop(e,tp,eg,ep,ev,re,r,rp)
	-- 若本次战斗阶段已记录过攻击怪兽，则直接返回不再重复记录。
	if Duel.GetFlagEffect(tp,39622156)~=0 then return end
	local fid=eg:GetFirst():GetFieldID()
	-- 为发动玩家注册持续至本次战斗阶段结束的FlagEffect标记，表示已有怪兽宣告攻击。
	Duel.RegisterFlagEffect(tp,39622156,RESET_PHASE+PHASE_BATTLE,0,1)
	e:GetLabelObject():SetLabel(fid)
end
-- 定义②效果的发动条件：检查本次战斗造成伤害时是否没有攻击对象（即直接攻击）。
function c39622156.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前攻击对象是否为nil，确认为直接攻击。
	return Duel.GetAttackTarget()==nil
end
-- 定义②效果的处理函数：取得进行攻击的怪兽和当前回合玩家，将该怪兽的控制权转移给从回合玩家来看的对方。
function c39622156.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次直接攻击的攻击怪兽。
	local tc=Duel.GetAttacker()
	-- 获取当前的回合玩家。
	local p=Duel.GetTurnPlayer()
	-- 将攻击怪兽的控制权移交给回合玩家的对方（`1-p`）。
	Duel.GetControl(tc,1-p)
end
