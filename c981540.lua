--ハーフ・アンブレイク
-- 效果：
-- 选择场上1只怪兽才能发动。这个回合，选择的怪兽不会被战斗破坏，那只怪兽的战斗发生的对自己的战斗伤害变成一半。
function c981540.initial_effect(c)
	-- 选择场上1只怪兽才能发动。这个回合，选择的怪兽不会被战斗破坏，那只怪兽的战斗发生的对自己的战斗伤害变成一半。（注：缺少 aux.bpcon 发动条件检查，具体缺陷见第 11 行注释。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c981540.target)
	e1:SetOperation(c981540.activate)
	-- 【真实脚本缺陷 / YGO400】本卡两个效果（不会被战斗破坏、对自己的战斗伤害减半）均为仅限本回合战斗阶段生效的临时效果（RESET_PHASE+PHASE_END），但 e1 未设置任何可进入战斗阶段的发动条件校验。按 OCG 针对此类纯本回合战阶效果的裁定（参看同类型官方裁定「バリア・リゾネーター」cid=9297：先攻第1回合、效果导致无法进战阶的回合以及主要阶段2/结束阶段均不可发动），当前脚本错误允许在先攻第1回合（被其他效果允许发动陷阱时）、跳过战阶回合（EFFECT_CANNOT_BP）、主要阶段2及结束阶段空发。结合 ocgcore field::is_able_to_enter_bp() 与 utility.lua 中 aux.bpcon（判定可进入战阶或当前处于 PHASE_BATTLE_START~PHASE_BATTLE），正确修复方式是在注册前补充 e1:SetCondition(aux.bpcon)（伤害步骤已因未加 EFFECT_FLAG_DAMAGE_STEP 自动禁止，符合官方裁定）。
	c:RegisterEffect(e1)
end
-- 目标函数：检查并选择场上1只怪兽（包含表侧及里侧守备表示，符合官方裁定）作为效果对象，同时在连锁处理前通过 chkc 校验再次确认对象仍在怪兽区域。
function c981540.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) end
	-- 发动条件校验：确认自己或对方怪兽区域至少存在1只可成为效果对象的怪兽（过滤函数为 nil，故不限制表示形式）。
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向发动玩家 tp 发送选择提示信息「请选择效果的对象」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让发动玩家 tp 从自己或对方怪兽区域选择1只怪兽并设为当前连锁的效果对象。
	Duel.SelectTarget(tp,nil,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- 效果处理函数：获取连锁对象并在其仍与本效果保持联系时，为其施加持续至回合结束的「不会被战斗破坏」和「相关战斗伤害对发动者减半」两个单卡效果。
function c981540.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁中指定的唯一效果对象怪兽卡 tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 这个回合，选择的怪兽不会被战斗破坏（注册 EFFECT_INDESTRUCTABLE_BATTLE，重置条件为离开/转里侧等标准重置及结束阶段）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 那只怪兽的战斗发生的对自己的战斗伤害变成一半（注册 EFFECT_CHANGE_INVOLVING_BATTLE_DAMAGE，重置条件为标准重置及结束阶段）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_CHANGE_INVOLVING_BATTLE_DAMAGE)
		-- 设置战斗伤害变更数值函数为 aux.ChangeBattleDamage(0,HALF_DAMAGE)。经核查 utility.lua，参数 0 判定的是 e:GetOwnerPlayer()==damp（而非控制者），因此即使对象是对方场上的怪兽，减半的也是「半伤不破」发动者所受的战斗伤害，符合官方裁定；且经核查 ocgcore processor.cpp，half_dam 为布尔标志，与魔王超龙、渊王等其他减半效果叠加时仍只减半而不会变为1/4，同样符合官方 FAQ（fid=13845、14427）。
		e2:SetValue(aux.ChangeBattleDamage(0,HALF_DAMAGE))
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
end
