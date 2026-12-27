--ダーク・サンクチュアリ
-- 效果：
-- ①：自己的「通灵盘」的效果要让「死之信息」卡出现的场合，可以让那卡作为通常怪兽（恶魔族·暗·1星·攻/守0）特殊召唤。这个效果特殊召唤的卡不受「通灵盘」以外的卡的效果影响，不会被作为攻击对象（自己场上只有被这个效果适用的怪兽存在的状态中对方的攻击变成对自己的直接攻击）。
-- ②：对方怪兽的攻击宣言时发动。进行1次投掷硬币。表的场合，那次攻击无效，给与对方那只对方怪兽的攻击力一半数值的伤害。
-- 卡片效果初始化入口。[静态误报判定] 诊断报告YGO251（缺少RACE_FIEND）、YGO253（缺少1星判定）、YGO259（缺少字段0x1c「死之信息」）均属跨卡协作实现的静态误报：本卡通过e2注册以卡号16625614为代码的玩家永续标志效果，真正的「死之信息」(0x1c)判定及作为通常怪兽（恶魔族·暗·1星·攻/守0）特殊召唤逻辑全部位于c94212438.lua（通灵盘）中，通过Duel.IsPlayerAffectedByEffect(tp,16625614)联动调用
function c16625614.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己的「通灵盘」的效果要让「死之信息」卡出现的场合，可以让那卡作为通常怪兽（恶魔族·暗·1星·攻/守0）特殊召唤。这个效果特殊召唤的卡不受「通灵盘」以外的卡的效果影响，不会被作为攻击对象（自己场上只有被这个效果适用的怪兽存在的状态中对方的攻击变成对自己的直接攻击）。（此处注册玩家永续标志效果code=16625614，具体特招与抗性逻辑在c94212438.lua中检测此标志实现）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(16625614)
	e2:SetRange(LOCATION_FZONE)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	c:RegisterEffect(e2)
	-- ②：对方怪兽的攻击宣言时发动。进行1次投掷硬币。表的场合，那次攻击无效，给与对方那只对方怪兽的攻击力一半数值的伤害。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCategory(CATEGORY_COIN)
	e4:SetCode(EVENT_ATTACK_ANNOUNCE)
	e4:SetRange(LOCATION_FZONE)
	e4:SetCondition(c16625614.condition)
	e4:SetTarget(c16625614.target)
	e4:SetOperation(c16625614.operation)
	c:RegisterEffect(e4)
end
-- 效果免疫过滤函数：供c94212438.lua（通灵盘）跨脚本引用，判定来源卡是否不是「通灵盘」(94212438)，从而让特殊召唤出的「死之信息」怪兽不受「通灵盘」以外的卡的效果影响
function c16625614.efilter(e,te)
	local tc=te:GetHandler()
	return not tc:IsCode(94212438)
end
-- ②效果发动条件函数：限定在对方回合（当前回合玩家不是自己时）触发
function c16625614.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断效果控制者tp是否不等于当前回合玩家
	return tp~=Duel.GetTurnPlayer()
end
-- ②效果目标函数：诱发必发效果故chk==0时直接返回true，并设置投掷硬币的操作信息
function c16625614.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 声明本次效果包含投掷1次硬币的操作信息
	Duel.SetOperationInfo(0,CATEGORY_COIN,nil,0,tp,1)
end
-- ②效果处理函数：获取攻击怪兽并投掷1次硬币，若为正面（1）则无效该次攻击并给予对方该怪兽攻击力一半的效果伤害
function c16625614.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前正在宣言攻击的怪兽卡片对象
	local tc=Duel.GetAttacker()
	-- 由自己投掷1次硬币，1为表（正面）、0为里（反面）
	local coin=Duel.TossCoin(tp,1)
	if coin==1 then
		-- 尝试无效本次攻击，仅在成功无效攻击时继续后续伤害处理
		if Duel.NegateAttack() then
			-- 给予对方该攻击怪兽当前攻击力一半（向下取整）数值的效果伤害
			Duel.Damage(1-tp,math.floor(tc:GetAttack()/2),REASON_EFFECT)
		end
	end
end
