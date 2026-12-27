--デルタ・アタッカー
-- 效果：
-- 这张卡仅当自己场上存在3只同名的通常怪兽（衍生物除外）时才能发动。这张卡发动的回合，这3只同名的通常怪兽可以对对方进行直接攻击。
function c39719977.initial_effect(c)
	-- 卡片发动效果：这张卡仅当自己场上存在3只同名的通常怪兽（衍生物除外）时才能发动。这张卡发动的回合，这3只同名的通常怪兽可以对对方进行直接攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c39719977.target)
	e1:SetOperation(c39719977.activate)
	-- 【真实缺陷/YGO400】本卡为仅在当回合赋予直接攻击能力的通常魔法（EFFECT_TYPE_ACTIVATE），未设置能否进入战斗阶段的条件检查；按 OCG 裁定及 ocgcore field.cpp:3671-3675，缺少 aux.bpcon 或 Duel.IsAbleToEnterBP() 会导致在先攻第1回合、主要阶段2、或被跳过/禁止战阶（EFFECT_CANNOT_BP）的回合仍可空发，应在注册 e1 前补充 e1:SetCondition(aux.bpcon)（另见 target/activate 处与官方 FAQ 关于“恰好3只”及处理时部分离场仍适用剩余怪兽的偏差）
	c:RegisterEffect(e1)
end
-- 过滤函数，检查卡片是否是表侧通常怪兽（非衍生物）且自己怪兽区另存在至少2只同名通常怪兽（非衍生物）
function c39719977.filter(c,tp)
	local tpe=c:GetType()
	return c:IsFaceup() and bit.band(tpe,TYPE_NORMAL)~=0 and bit.band(tpe,TYPE_TOKEN)==0
		-- 检查自己怪兽区除当前卡 c 外是否存在至少2只同名的非衍生物表侧通常怪兽（注意：用的是“至少2只”，若场上存在4只同名通常怪兽也会通过，与官方补充信息“恰好3只”存在偏差）
		and Duel.IsExistingMatchingCard(c39719977.filter2,tp,LOCATION_MZONE,0,2,c,c:GetCode())
end
-- 辅助过滤函数，检查卡片是否是与指定卡号 code 同名的非衍生物表侧通常怪兽
function c39719977.filter2(c,code)
	local tpe=c:GetType()
	return c:IsFaceup() and bit.band(tpe,TYPE_NORMAL)~=0 and bit.band(tpe,TYPE_TOKEN)==0 and c:IsCode(code)
end
-- 发动条件检查函数，验证为卡片发动并检测自己怪兽区是否存在满足条件的同名通常怪兽组合（【潜在缺陷】未拦截先攻第1回合/主要阶段2/无法进战阶回合，且未排除同名怪兽超过3只的场合）
function c39719977.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsHasType(EFFECT_TYPE_ACTIVATE)
		-- 检查自己怪兽区是否存在至少3只满足 c39719977.filter 条件的怪兽（官方补充信息要求“恰好3只”，此写法对4只同名或处理时部分离场的边界均存在偏差）
		and Duel.IsExistingMatchingCard(c39719977.filter,tp,LOCATION_MZONE,0,3,nil,tp) end
end
-- 效果处理函数，获取满足条件的同名通常怪兽并赋予本回合直接攻击能力（【缺陷】未锁定发动时那3只怪兽，详见第26行注释）
function c39719977.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本偏差】效果处理时再次以 filter（要求另存在至少2只同名通常怪兽）重新筛选全场；若连锁中其中1只离场导致仅剩2只，则会返回空组使剩余怪兽均无法获得直接攻击，违背官方补充信息（处理时部分离开怪兽区仍对剩余怪兽适用）
	local g=Duel.GetMatchingGroup(c39719977.filter,tp,LOCATION_MZONE,0,nil,tp)
	local tc=g:GetFirst()
	while tc do
		-- 这张卡发动的回合，这3只同名的通常怪兽可以对对方进行直接攻击（赋予单卡直接攻击效果，持续至回合结束）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DIRECT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		tc=g:GetNext()
	end
end
