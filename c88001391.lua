--地縛死霊ゾーマ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡发动后变成持有以下效果的效果怪兽（不死族·暗·4星·攻1800/守500）在怪兽区域特殊召唤（也当作陷阱卡使用）。
-- ●可以攻击的对方怪兽必须向这张卡作出攻击。
-- ②：这张卡的效果特殊召唤的这张卡被对方怪兽的攻击破坏的场合发动。给与对方让这张卡破坏的怪兽的原本攻击力2倍数值的伤害（最多3000）。
local s,id,o=GetID()
-- 注册卡片两个效果：e1为陷阱怪兽发动并特殊召唤自身的效果，e2为被对方怪兽攻击破坏时给予伤害的诱发必发效果（各自带有同名卡1回合1次限制）。
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡发动后变成持有以下效果的效果怪兽（不死族·暗·4星·攻1800/守500）在怪兽区域特殊召唤（也当作陷阱卡使用）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCountLimit(1,id)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：这张卡的效果特殊召唤的这张卡被对方怪兽的攻击破坏的场合发动。给与对方让这张卡破坏的怪兽的原本攻击力2倍数值的伤害（最多3000）。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCountLimit(1,id+o)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetCondition(s.damcon)
	e2:SetTarget(s.damtg)
	e2:SetOperation(s.damop)
	c:RegisterEffect(e2)
end
-- ①效果的Target回调：检测自己怪兽区有空位且玩家能否将此陷阱怪兽以指定参数特殊召唤。注：【静态分析YGO341提示真实缺陷】s.target在chk==0中缺少e:IsCostChecked()校验（ocgcore已提供Effect.IsCostChecked），按现代ygopro脚本规范，若被其他效果以复制/免代价方式调用此Target时无法区分正常发动与复制发动，容易误判通过并在activate中对调用方卡片错误执行AddMonsterAttribute和SpecialSummon。应在chk==0条件中加入e:IsCostChecked()校验。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己怪兽区域是否有至少1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and
		-- 检查玩家是否可以特殊召唤卡号为id的4星不死族暗属性攻1800/守500的效果陷阱怪兽。
		Duel.IsPlayerCanSpecialSummonMonster(tp,id,0,TYPES_EFFECT_TRAP_MONSTER,1800,500,4,RACE_ZOMBIE,ATTRIBUTE_DARK) end
	-- 登记操作信息：本连锁预计特殊召唤这张卡自身。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的Operation回调：再次确认可特殊召唤后赋予自身效果怪兽属性（也作陷阱卡使用）并表侧特殊召唤到怪兽区，随后在自身注册可以攻击的对方怪兽必须攻击这张卡的永续效果e2和e3。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再次确认玩家仍满足特殊召唤该陷阱怪兽的条件，否则不执行后续处理。
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,id,0,TYPES_EFFECT_TRAP_MONSTER,1800,500,4,RACE_ZOMBIE,ATTRIBUTE_DARK) then return end
	c:AddMonsterAttribute(TYPE_EFFECT+TYPE_TRAP)
	-- 以SUMMON_VALUE_SELF标记将这张卡表侧特殊召唤到自己怪兽区域。
	Duel.SpecialSummon(c,SUMMON_VALUE_SELF,tp,tp,true,false,POS_FACEUP)
	-- ●可以攻击的对方怪兽必须向这张卡作出攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_MUST_ATTACK)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_MUST_ATTACK_MONSTER)
	e3:SetValue(s.atklimit)
	c:RegisterEffect(e3)
end
-- 强制攻击目标限制函数：只允许攻击效果持有者（这张卡自身）。
function s.atklimit(e,c)
	return c==e:GetHandler()
end
-- ②效果的Condition回调：确认这张卡是由自身效果特殊召唤、因战斗破坏且此前归自己控制，并且是被对方怪兽攻击的对象。
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取此次战斗的攻击怪兽。
	local a=Duel.GetAttacker()
	return c:GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF and c:IsReason(REASON_BATTLE) and c:IsPreviousControler(tp)
		-- 确认这张卡是被攻击方，且攻击者存在并目前在对方场上或此前归对方控制（兼容攻击者同归于尽离场的场合）。
		and c==Duel.GetAttackTarget() and a and ((a:IsControler(1-tp) and a:IsOnField()) or a:IsPreviousControler(1-tp))
end
-- ②效果的Target回调：计算破坏这张卡的对方怪兽的原本攻击力（在场上取GetBaseAttack，离场取卡面印刷攻击力GetTextAttack，负值按0处理）的2倍并限制上限3000，登记给对方造成伤害的操作信息。
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local bc=e:GetHandler():GetBattleTarget()
	local dam=0
	if bc:IsLocation(LOCATION_MZONE) then
		dam=bc:GetBaseAttack()
	else
		dam=bc:GetTextAttack()
	end
	if dam<0 then dam=0 end
	dam=math.min(3000,dam*2)
	-- 将连锁的目标玩家设为对方（1-tp）。
	Duel.SetTargetPlayer(1-tp)
	-- 将连锁的目标数值参数设为计算出的伤害值dam。
	Duel.SetTargetParam(dam)
	-- 登记操作信息：预计给与对方dam点效果伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,dam)
end
-- ②效果的Operation回调：读取连锁记录的目标玩家和伤害数值，给予对方效果伤害。
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁记录的目标玩家p与伤害数值d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 对玩家p造成d点效果伤害（REASON_EFFECT）。
	Duel.Damage(p,d,REASON_EFFECT)
end
