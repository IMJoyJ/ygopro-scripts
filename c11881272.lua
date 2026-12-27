--フェイバリット・ヒーロー
-- 效果：
-- 5星以上的「英雄」怪兽才能装备。这个卡名的②的效果1回合只能使用1次。
-- ①：自己的场地区域有卡存在的场合，装备怪兽攻击力上升原本守备力数值，对方不能把装备怪兽作为效果的对象。
-- ②：自己·对方的战斗阶段开始时才能发动。从自己的手卡·卡组把1张场地魔法卡发动。
-- ③：装备怪兽的攻击破坏对方怪兽时，把这张卡送去墓地才能发动。那只攻击怪兽只再1次可以继续攻击。
function c11881272.initial_effect(c)
	-- 5星以上的「英雄」怪兽才能装备。（发动时以场上1只表侧表示5星以上的「英雄」怪兽为对象并装备此卡）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c11881272.target)
	e1:SetOperation(c11881272.operation)
	c:RegisterEffect(e1)
	-- 5星以上的「英雄」怪兽才能装备。（注册单卡装备限制EFFECT_EQUIP_LIMIT，约束合法装备对象）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(c11881272.eqlimit)
	c:RegisterEffect(e2)
	-- ①：自己的场地区域有卡存在的场合，装备怪兽攻击力上升原本守备力数值
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(c11881272.atkval)
	e3:SetCondition(c11881272.atkcon)
	c:RegisterEffect(e3)
	-- ①：自己的场地区域有卡存在的场合，对方不能把装备怪兽作为效果的对象。（注：e4缺少EFFECT_FLAG_IGNORE_IMMUNE，全抗装备怪兽无法适用该抗性，见第30行）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	-- 【真实缺陷 YGO317】ocgcore的card::is_capable_be_effect_target通过filter_effect(EFFECT_CANNOT_BE_EFFECT_TARGET)收集效果时会校验对象抗性，e4未设置EFFECT_FLAG_IGNORE_IMMUNE，导致带有不受效果影响等全抗效果的装备怪兽无法正常适用此取对象抗性，应补充EFFECT_FLAG_IGNORE_IMMUNE
	e4:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	-- 设定取对象限制判定函数aux.tgoval，仅禁止对方的卡的效果以装备怪兽为对象
	e4:SetValue(aux.tgoval)
	e4:SetCondition(c11881272.atkcon)
	c:RegisterEffect(e4)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己·对方的战斗阶段开始时才能发动。从自己的手卡·卡组把1张场地魔法卡发动。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(11881272,0))
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_PHASE+PHASE_BATTLE_START)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCountLimit(1,11881272)
	e5:SetTarget(c11881272.acttg)
	e5:SetOperation(c11881272.actop)
	c:RegisterEffect(e5)
	-- ③：装备怪兽的攻击破坏对方怪兽时，把这张卡送去墓地才能发动。那只攻击怪兽只再1次可以继续攻击。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(11881272,1))
	e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e6:SetCode(EVENT_BATTLE_DESTROYING)
	e6:SetRange(LOCATION_SZONE)
	e6:SetCondition(c11881272.chacon)
	e6:SetCost(c11881272.chacost)
	e6:SetOperation(c11881272.chaop)
	c:RegisterEffect(e6)
end
-- 装备对象过滤函数：判断怪兽是否为表侧表示、5星以上且属于「英雄」（0x8）字段
function c11881272.eqfilter(c)
	return c:IsFaceup() and c:IsLevelAbove(5) and c:IsSetCard(0x8)
end
-- 发动效果的target函数：校验并选取场上1只满足条件的「英雄」怪兽作为对象，同时登记装备操作信息
function c11881272.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c11881272.eqfilter(chkc) end
	-- 发动条件检查：确认双方怪兽区是否存在至少1只表侧表示5星以上的「英雄」怪兽
	if chk==0 then return Duel.IsExistingTarget(c11881272.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向自己发送「请选择要装备的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让自己在双方怪兽区选择1只满足条件的「英雄」怪兽作为效果对象
	Duel.SelectTarget(tp,c11881272.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记当前连锁的操作信息：将这张卡执行装备操作（CATEGORY_EQUIP）
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 发动效果的operation函数：若此卡与对象怪兽仍与本效果有联系且对象满足装备条件，则将此卡装备给该怪兽
function c11881272.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁选取的装备对象怪兽
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and c11881272.eqfilter(tc) then
		-- 把这张卡作为装备卡装备给对象怪兽tc
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- 装备限制判定函数：仅允许装备在5星以上的「英雄」（0x8）怪兽上
function c11881272.eqlimit(e,c)
	return c:IsLevelAbove(5) and c:IsSetCard(0x8)
end
-- 攻击力增幅数值计算函数：返回装备怪兽的原本守备力
function c11881272.atkval(e,c)
	return e:GetHandler():GetEquipTarget():GetBaseDefense()
end
-- ①效果适用条件函数：检查自己场地区域是否有卡存在
function c11881272.atkcon(e)
	-- 判断自己的场地区域（LOCATION_FZONE）是否存在至少1张卡
	return Duel.IsExistingMatchingCard(aux.TRUE,e:GetHandlerPlayer(),LOCATION_FZONE,0,1,nil)
end
-- 场地魔法卡过滤函数：判断是否为场地魔法卡且其发动效果在当前时点可发动
function c11881272.actfilter(c,tp)
	return c:IsType(TYPE_FIELD) and c:GetActivateEffect():IsActivatable(tp,true,true)
end
-- ②效果的target函数：检查手卡·卡组是否存在可发动的场地魔法卡，并记录当前阶段是否尚无玩家操作
function c11881272.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己的手卡·卡组是否存在至少1张可发动的场地魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(c11881272.actfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,tp) end
	-- 检查当前战斗阶段开始时是否尚无玩家操作（CheckPhaseActivity），若是则设label为1用于在效果处理中临时放行场地魔法可发动性判定，否则设为0
	if not Duel.CheckPhaseActivity() then e:SetLabel(1) else e:SetLabel(0) end
end
-- ②效果的operation函数：从手卡·卡组选择1张场地魔法卡，将原有场地按规则送墓后表侧置入自己场地区域，消费发动次数、执行Cost并触发场地发动事件
function c11881272.actop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送「请选择要发动的场地魔法卡」的提示
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(11881272,2))  --"请选择要发动的场地魔法卡"
	-- 若label为1，为自己注册持续至本次连锁结束的临时标识效果11881272以便在阶段开始时通过场地魔法可发动性检测
	if e:GetLabel()==1 then Duel.RegisterFlagEffect(tp,11881272,RESET_CHAIN,0,1) end
	-- 让玩家从自己的手卡·卡组选择1张可发动的场地魔法卡
	local g=Duel.SelectMatchingCard(tp,c11881272.actfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,tp)
	-- 立即清除临时标识效果11881272
	Duel.ResetFlagEffect(tp,11881272)
	local tc=g:GetFirst()
	if tc then
		local te=tc:GetActivateEffect()
		-- 若label为1，在执行第二次可发动性检查前再次临时注册标识效果11881272
		if e:GetLabel()==1 then Duel.RegisterFlagEffect(tp,11881272,RESET_CHAIN,0,1) end
		local b=te:IsActivatable(tp,true,true)
		if b then
			-- 清除临时标识效果11881272
			Duel.ResetFlagEffect(tp,11881272)
			-- 获取自己场地区域（LOCATION_FZONE）当前存在的卡
			local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
			if fc then
				-- 若自己场地区域已有卡，则依规则将其送去墓地
				Duel.SendtoGrave(fc,REASON_RULE)
				-- 插入效果中断，使原有场地送墓与新场地置入视为不同时处理
				Duel.BreakEffect()
			end
			-- 将选择的场地魔法卡表侧表示移动到自己的场地区域并立即适用效果
			Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
			te:UseCountLimit(tp,1,true)
			local tep=tc:GetControler()
			local cost=te:GetCost()
			if cost then cost(te,tep,eg,ep,ev,re,r,rp,1) end
			-- 手动触发场地魔法发动事件（4179255），供依赖场地发动时点的效果响应
			Duel.RaiseEvent(tc,4179255,te,0,tp,tp,Duel.GetCurrentChain())
		end
	end
end
-- ③效果的发动条件函数：确认攻击者是装备怪兽、仍与战斗关联、破坏的是对方怪兽且允许继续攻击
function c11881272.chacon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- 判定当前攻击者是否为装备怪兽、仍与本次战斗相关、对象为对方怪兽（STATUS_OPPO_BATTLE）且满足追加攻击条件（IsChainAttackable）
	return Duel.GetAttacker()==ec and ec:IsRelateToBattle() and ec:IsStatus(STATUS_OPPO_BATTLE) and ec:IsChainAttackable()
end
-- ③效果的Cost函数：确认并把这张卡作为Cost送去墓地
function c11881272.chacost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 作为发动Cost将这张卡送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- ③效果的operation函数：使那只攻击怪兽获得继续攻击机会
function c11881272.chaop(e,tp,eg,ep,ev,re,r,rp)
	-- 执行Duel.ChainAttack()，使刚才攻击破坏对方怪兽的攻击怪兽再进行1次攻击
	Duel.ChainAttack()
end
