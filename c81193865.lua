--エターナル・エヴォリューション・バースト
-- 效果：
-- 机械族融合怪兽才能装备。
-- ①：只要这张卡在魔法与陷阱区域存在，自己战斗阶段中对方不能把魔法·陷阱·怪兽的效果发动。
-- ②：装备怪兽向对方怪兽攻击的伤害步骤结束时，从自己墓地把1只「电子龙」怪兽除外才能发动。装备怪兽向对方怪兽可以继续攻击。这个效果发动的回合，装备怪兽以外的自己怪兽不能攻击。
function c81193865.initial_effect(c)
	-- 机械族融合怪兽才能装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c81193865.target)
	e1:SetOperation(c81193865.operation)
	c:RegisterEffect(e1)
	-- 机械族融合怪兽才能装备。
	local e2=Effect.CreateEffect(c)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetValue(c81193865.eqlimit)
	c:RegisterEffect(e2)
	-- ①：只要这张卡在魔法与陷阱区域存在，自己战斗阶段中对方不能把魔法·陷阱·怪兽的效果发动。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EFFECT_CANNOT_ACTIVATE)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(0,1)
	e3:SetCondition(c81193865.actcon)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	-- ②：装备怪兽向对方怪兽攻击的伤害步骤结束时，从自己墓地把1只「电子龙」怪兽除外才能发动。装备怪兽向对方怪兽可以继续攻击。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(81193865,0))
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DAMAGE_STEP_END)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCondition(c81193865.cacon)
	e4:SetCost(c81193865.cacost)
	e4:SetTarget(c81193865.catg)
	e4:SetOperation(c81193865.caop)
	c:RegisterEffect(e4)
	if not c81193865.global_check then
		c81193865.global_check=true
		c81193865[0]=0
		c81193865[1]=0
		-- 用于追踪②效果誓约：记录每回合各玩家已宣言过攻击的怪兽数量与已攻击怪兽标记，防止先用其他怪兽攻击后再发动本卡的②效果。
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_ATTACK_ANNOUNCE)
		ge1:SetOperation(c81193865.checkop)
		-- 在决斗中全局注册攻击宣言监听效果ge1，用于统计各玩家本回合宣言过攻击的不同怪兽数量。
		Duel.RegisterEffect(ge1,0)
		-- 用于②效果誓约：在每回合抽卡阶段开始时将双方已宣言攻击的怪兽计数清零。
		local ge2=Effect.CreateEffect(c)
		ge2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge2:SetCode(EVENT_PHASE_START+PHASE_DRAW)
		ge2:SetOperation(c81193865.clear)
		-- 在决斗中全局注册抽卡阶段开始时的重置效果ge2，每回合将攻击计数表归零。
		Duel.RegisterEffect(ge2,0)
	end
end
-- 攻击宣言时触发：若该攻击怪兽本回合尚未被标记，则将其控制者的攻击计数加1，并给该怪兽注册持续到回合结束的标记。
function c81193865.checkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	if tc:GetFlagEffect(81193865)==0 then
		c81193865[ep]=c81193865[ep]+1
		tc:RegisterFlagEffect(81193865,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end
-- 抽卡阶段开始时将双方本回合已宣言攻击的不同怪兽计数重置为0。
function c81193865.clear(e,tp,eg,ep,ev,re,r,rp)
	c81193865[0]=0
	c81193865[1]=0
end
-- 装备对象限制判定：仅允许机械族融合怪兽装备这张卡。
function c81193865.eqlimit(e,c)
	return c:IsRace(RACE_MACHINE) and c:IsType(TYPE_FUSION)
end
-- 过滤可选装备对象：必须是表侧表示的机械族融合怪兽。
function c81193865.eqfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_MACHINE) and c:IsType(TYPE_FUSION)
end
-- 装备魔法发动时的对象选择与操作信息登记：选择双方场上1只满足条件的表侧机械族融合怪兽作为装备对象。
function c81193865.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c81193865.eqfilter(chkc) end
	-- 检查双方怪兽区域是否存在至少1只表侧表示的机械族融合怪兽可作为装备对象。
	if chk==0 then return Duel.IsExistingTarget(c81193865.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向玩家显示选择提示：请选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从双方怪兽区域选择1只表侧表示的机械族融合怪兽作为本卡的装备对象。
	Duel.SelectTarget(tp,c81193865.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置当前连锁的操作信息：将这张卡本身作为装备操作的对象登记（CATEGORY_EQUIP）。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 装备魔法发动时的效果处理：若本卡与目标怪兽均仍与效果关联且目标为表侧表示，则将本卡装备给该怪兽。
function c81193865.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的装备对象怪兽。
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡装备给目标怪兽。
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- ①效果的生效条件：仅在自己的战斗阶段期间生效。
function c81193865.actcon(e)
	-- 获取当前的决斗阶段。
	local ph=Duel.GetCurrentPhase()
	-- 判定当前是否为本卡控制者的回合，且阶段处于战斗阶段开始至战斗阶段结束之间。
	return Duel.GetTurnPlayer()==e:GetHandler():GetControler() and ph>=PHASE_BATTLE_START and ph<=PHASE_BATTLE
end
-- ②效果的发动条件：仅在装备怪兽向对方怪兽攻击的伤害步骤结束时才能发动。
function c81193865.cacon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前进行攻击的怪兽是否为本卡的装备怪兽，且存在攻击对象（即不是直接攻击）。
	return Duel.GetAttacker()==e:GetHandler():GetEquipTarget() and Duel.GetAttackTarget()~=nil
end
-- 过滤②效果代价：筛选墓地中可除外作为代价的「电子龙」卡片（注：此处缺少 c:IsType(TYPE_MONSTER) 判定，见第94行诊断）。
function c81193865.cafilter(c)
	-- 【潜在脚本缺陷·YGO264】卡文②明确限定从自己墓地把1只「电子龙」怪兽除外，但墓地（非怪兽区）过滤函数 c81193865.cafilter 仅检查了 c:IsSetCard(0x1093) 与 c:IsAbleToRemoveAsCost()，缺少 c:IsType(TYPE_MONSTER)；一旦「电子龙」字段存在或后续扩充魔法·陷阱卡，将会误检并错误允许将魔陷卡除外作为代价，正确写法应补充 c:IsType(TYPE_MONSTER)。
	return c:IsSetCard(0x1093) and c:IsAbleToRemoveAsCost()
end
-- ②效果的发动代价检查与支付：要求墓地有可除外的「电子龙」卡，且本回合装备怪兽以外的自己怪兽尚未宣言过攻击。
function c81193865.cacost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己墓地是否存在至少1张满足 cafilter 条件的卡可作为除外代价。
	if chk==0 then return Duel.IsExistingMatchingCard(c81193865.cafilter,tp,LOCATION_GRAVE,0,1,nil)
		and (c81193865[tp]==0 or c:GetEquipTarget():GetFlagEffect(81193865)~=0) end
	-- 这个效果发动的回合，装备怪兽以外的自己怪兽不能攻击。同时从自己墓地把1只「电子龙」怪兽除外。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_OATH+EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c81193865.ftarget)
	e1:SetLabel(c:GetEquipTarget():GetFieldID())
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向玩家注册持续到回合结束的誓约限制效果：禁止装备怪兽以外的自己怪兽在本回合攻击。
	Duel.RegisterEffect(e1,tp)
	-- 向玩家显示选择提示：请选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地选择1张满足 cafilter 条件的卡（注：因 cafilter 漏写 TYPE_MONSTER，存在误检非怪兽字段卡的风险）。
	local g=Duel.SelectMatchingCard(tp,c81193865.cafilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的卡片表侧表示除外以支付发动代价。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 不能攻击的目标过滤：排除发动时记录的装备怪兽FieldID，使其他所有自己怪兽受到不能攻击限制。
function c81193865.ftarget(e,c)
	return e:GetLabel()~=c:GetFieldID()
end
-- ②效果的发动合法性检查：确认对方场上仍有怪兽且装备怪兽能够进行追加攻击。
function c81193865.catg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方怪兽区域是否存在至少1只怪兽（确保本次追加攻击是向对方怪兽发动的）。
	if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0
		and e:GetHandler():GetEquipTarget():IsChainAttackable(0,true) end
end
-- ②效果的处理：若装备怪兽仍与战斗关联，则使其可以继续攻击，并限制本次追加攻击不能直接攻击对方玩家。
function c81193865.caop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ec=c:GetEquipTarget()
	if not ec:IsRelateToBattle() then return end
	-- 使装备怪兽获得再进行1次攻击的机会。
	Duel.ChainAttack()
	-- 限制本次追加攻击为「向对方怪兽可以继续攻击」：给装备怪兽施加不会被无效的不能直接攻击效果，持续至战斗阶段伤害计算结束。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE+PHASE_DAMAGE_CAL)
	ec:RegisterEffect(e1)
end
