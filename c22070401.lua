--スターヴ・ヴェネミー・リーサルドーズ・ドラゴン
-- 效果：
-- ←1 【灵摆】 1→
-- ①：1回合1次，自己主要阶段才能发动。给对方场上的全部表侧表示怪兽各放置1个蛊指示物。
-- ②：龙族·暗属性怪兽以外的场上的怪兽的攻击力下降场上的蛊指示物数量×200。
-- 【怪兽效果】
-- 暗属性灵摆怪兽×3
-- ①：每次场上的卡被送去墓地，每有1张给这张卡放置1个蛊指示物。
-- ②：龙族·暗属性怪兽以外的场上的怪兽的攻击力下降场上的蛊指示物数量×200。
-- ③：1回合1次，自己主要阶段才能发动。对方场上的全部表侧表示怪兽的效果直到回合结束时无效。
-- ④：怪兽区域的这张卡被战斗·效果破坏的场合才能发动。这张卡在自己的灵摆区域放置。
function c22070401.initial_effect(c)
	c:EnableReviveLimit()
	-- 指定融合素材：3只暗属性灵摆怪兽
	aux.AddFusionProcFunRep(c,c22070401.ffilter,3,true)
	-- 赋予灵摆属性（不自动注册灵摆卡的发动效果，由自身卡类决定）
	aux.EnablePendulumAttribute(c,false)
	-- 灵摆①：1回合1次，自己主要阶段才能发动。给对方场上的全部表侧表示怪兽各放置1个蛊指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(22070401,0))
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c22070401.cttg)
	e1:SetOperation(c22070401.ctop)
	c:RegisterEffect(e1)
	-- 灵摆②：龙族·暗属性怪兽以外的场上的怪兽的攻击力下降场上的蛊指示物数量×200。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_PZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(c22070401.atktg)
	e2:SetValue(c22070401.atkval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetRange(LOCATION_MZONE)
	c:RegisterEffect(e3)
	-- 怪兽①：每次场上的卡被送去墓地，每有1张给这张卡放置1个蛊指示物。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetOperation(c22070401.counter)
	c:RegisterEffect(e4)
	-- 怪兽③：1回合1次，自己主要阶段才能发动。对方场上的全部表侧表示怪兽的效果直到回合结束时无效。【缺陷提示】效果处理内注册的 EFFECT_DISABLE_EFFECT 缺少 SetValue(RESET_TURN_SET)，对象怪兽发动效果后若被变为里侧表示，派生的无效标记可能无法正确重置。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(22070401,1))
	e5:SetCategory(CATEGORY_DISABLE)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1)
	e5:SetTarget(c22070401.target)
	e5:SetOperation(c22070401.operation)
	c:RegisterEffect(e5)
	-- 怪兽④：怪兽区域的这张卡被战斗·效果破坏的场合才能发动。这张卡在自己的灵摆区域放置。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(22070401,2))
	e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e6:SetCode(EVENT_DESTROYED)
	e6:SetProperty(EFFECT_FLAG_DELAY)
	e6:SetCondition(c22070401.pencon)
	e6:SetTarget(c22070401.pentg)
	e6:SetOperation(c22070401.penop)
	c:RegisterEffect(e6)
end
c22070401.mentioned_counter={
	[0x104f]=true,
}
-- 融合素材过滤函数：筛选暗属性的灵摆怪兽
function c22070401.ffilter(c)
	return c:IsFusionAttribute(ATTRIBUTE_DARK) and c:IsFusionType(TYPE_PENDULUM)
end
-- 蛊指示物过滤函数：筛选表侧表示且能放置1个蛊指示物（0x104f）的卡
function c22070401.ctfilter(c)
	return c:IsFaceup() and c:IsCanAddCounter(0x104f,1)
end
-- 灵摆①效果的发动检查与信息设置：确认对方怪兽区至少有1只可放置蛊指示物的表侧表示怪兽，并登记放置指示物的操作信息
function c22070401.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方场上是否存在至少1只表侧表示且能放置蛊指示物的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c22070401.ctfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 设置当前连锁的操作信息：包含放置蛊指示物（0x104f）的效果分类
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0x104f)
end
-- 灵摆①效果处理：若自身仍与效果关联，则获取对方场上全部符合条件的表侧表示怪兽，逐一放置1个蛊指示物
function c22070401.ctop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 获取对方怪兽区全部表侧表示且能放置蛊指示物的怪兽组
	local g=Duel.GetMatchingGroup(c22070401.ctfilter,tp,0,LOCATION_MZONE,nil)
	local tc=g:GetFirst()
	while tc do
		tc:AddCounter(0x104f,1)
		tc=g:GetNext()
	end
end
-- 怪兽②与灵摆②的适用对象过滤：龙族·暗属性以外的怪兽
function c22070401.atktg(e,c)
	return not (c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_DARK))
end
-- 怪兽②与灵摆②的攻击力变化值计算：全场蛊指示物总数×(-200)
function c22070401.atkval(e,c)
	-- 统计双方场上全部蛊指示物（0x104f）的数量并乘以-200作为攻击力增减值
	return Duel.GetCounter(0,1,1,0x104f)*-200
end
-- 送墓指示物计数过滤：仅计算从场上送去墓地的卡
function c22070401.cfilter(c)
	return c:IsPreviousLocation(LOCATION_ONFIELD)
end
-- 怪兽①的不入连锁处理：统计本次送去墓地的卡中从场上送墓的数量，若大于0则给自身放置对应数量的蛊指示物
function c22070401.counter(e,tp,eg,ep,ev,re,r,rp)
	local ct=eg:FilterCount(c22070401.cfilter,nil)
	if ct>0 then
		e:GetHandler():AddCounter(0x104f,ct)
	end
end
-- 怪兽③效果的发动检查与信息设置：确认对方场上存在至少1只表侧表示且未被无效的效果怪兽，并登记无效化操作信息
function c22070401.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方怪兽区是否存在至少1只符合 aux.NegateMonsterFilter 的怪兽（此处排除参数 e:GetHandler() 因自身在自己场上，实际无影响）
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,e:GetHandler()) end
	-- 获取对方怪兽区符合条件的怪兽组用于设置操作信息
	local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,e:GetHandler())
	-- 设置当前连锁的操作信息：无效对方场上符合条件的怪兽效果
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,g:GetCount(),0,0)
end
-- 怪兽③效果处理：遍历对方场上全部表侧表示且未被无效的效果怪兽，依次赋予直到回合结束时的 EFFECT_DISABLE 与 EFFECT_DISABLE_EFFECT。【缺陷提示】e2 缺少 SetValue(RESET_TURN_SET)。
function c22070401.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果处理时对方怪兽区全部符合条件的怪兽组
	local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,nil)
	local tc=g:GetFirst()
	while tc do
		-- 对方场上的全部表侧表示怪兽的效果直到回合结束时无效。（赋予怪兽效果无效状态 EFFECT_DISABLE）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 对方场上的全部表侧表示怪兽的效果直到回合结束时无效。（赋予效果无效状态 EFFECT_DISABLE_EFFECT）【缺陷提示】此处未调用 e2:SetValue(RESET_TURN_SET)，在 ocgcore 中派生的 EFFECT_DISABLE_CHAIN 的 reset_flag 将不包含 RESET_TURN_SET。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷 / YGO307】单卡无效化效果 e2 (EFFECT_DISABLE_EFFECT) 缺少 e2:SetValue(RESET_TURN_SET)。依据 ocgcore/processor.cpp:2060-2068，派生给被无效卡的 EFFECT_DISABLE_CHAIN 会使用 RESET_EVENT | deffect->get_value() 作为重置标志；未设 SetValue 时 get_value() 为 0，怪兽发动效果后若被变为里侧表示，无效标记不会随里侧重置而解除，应补写 e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
end
-- 怪兽④发动条件：因战斗或效果被破坏，且破坏前位于怪兽区并表侧表示
function c22070401.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return bit.band(r,REASON_EFFECT+REASON_BATTLE)~=0 and c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
end
-- 怪兽④发动检查：确认自己的灵摆区至少有1个空位
function c22070401.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己0号或1号灵摆区是否至少有一处为空
	if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
end
-- 怪兽④效果处理：若自身仍与效果关联，则表侧表示放置到自己的灵摆区
function c22070401.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡表侧表示移动到自己的灵摆区并开始适用其效果
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
