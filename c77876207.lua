--財宝への隠し通路
-- 效果：
-- 选择自己场上的1只表侧表示存在的攻击力1000以下的怪兽。这个回合，选择的怪兽可以直接攻击对方玩家。
function c77876207.initial_effect(c)
	-- 对应效果原文：“选择自己场上的1只表侧表示存在的攻击力1000以下的怪兽。这个回合，选择的怪兽可以直接攻击对方玩家。”（注：该通常魔法仅施加本回合战阶相关的临时效果，但脚本未检测能否进入战斗阶段，存在 YGO400 裁定缺陷，详见第11行诊断。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c77876207.target)
	e1:SetOperation(c77876207.activate)
	-- 【真实缺陷 / YGO400】该通常魔法的唯一效果是赋予目标怪兽“这个回合可以直接攻击”，但注册时未设置 e1:SetCondition(aux.bpcon)，target 中也未检测 Duel.IsAbleToEnterBP()。按 OCG 裁定，纯本回合战阶相关效果在无法进入战斗阶段的回合（先攻第1回合、受到 EFFECT_CANNOT_BP 影响跳过战阶）以及主要阶段2/结束阶段不可空发；当前脚本会错误允许在这些时段发动。正确思路：补充 e1:SetCondition(aux.bpcon) 或在 target 的 chk==0 分支加入 Duel.IsAbleToEnterBP()（对通常魔法可限定为可进战阶的主要阶段1）。
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选表侧表示且攻击力在1000以下的怪兽（含0）。
function c77876207.filter(c)
	return c:IsFaceup() and c:IsAttackBelow(1000)
end
-- 目标检查与取对象函数：包含合法性复核（chkc）、发动条件检测（chk==0），并让玩家选择自己场上1只符合条件的怪兽作为效果对象。
function c77876207.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c77876207.filter(chkc) end
	-- 发动条件检查：确认自己怪兽区存在至少1只可成为对象的表侧表示且攻击力1000以下的怪兽（缺陷：此处未检测 Duel.IsAbleToEnterBP()）。
	if chk==0 then return Duel.IsExistingTarget(c77876207.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向控制者发送选择提示信息“请选择表侧表示的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从自己怪兽区选择1只表侧表示且攻击力1000以下的怪兽作为本次发动的对象。
	Duel.SelectTarget(tp,c77876207.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 效果处理函数：获取目标怪兽，若仍与效果关联且为表侧表示，则赋予其本回合可直接攻击的效果。
function c77876207.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选取的当前连锁对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 对应效果原文：“这个回合，选择的怪兽可以直接攻击对方玩家。”（为目标怪兽注册持续到本回合结束、离场或变为里侧表示时重置的 EFFECT_DIRECT_ATTACK 效果。）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DIRECT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
