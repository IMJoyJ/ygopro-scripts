--ジェット・ロイド
-- 效果：
-- 这张卡被对方怪兽选作为攻击对象时，这张卡的控制者可以从手卡发动陷阱卡。
function c43697559.initial_effect(c)
	-- 这张卡被对方怪兽选作为攻击对象时，这张卡的控制者可以从手卡发动陷阱卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(43697559,0))
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EVENT_BE_BATTLE_TARGET)
	e1:SetOperation(c43697559.operation)
	c:RegisterEffect(e1)
end
-- 不入连锁的连续效果处理：在当前连锁中为这张卡的控制者tp临时注册允许从手卡发动陷阱卡的场地效果
function c43697559.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这张卡的控制者可以从手卡发动陷阱卡。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	-- 【体验缺陷提示 / YGO321】设置效果代码为EFFECT_TRAP_ACT_IN_HAND（允许从手卡发动陷阱卡）；该特权效果未调用SetDescription设置描述文本，当多个同类特权效果同时生效时，客户端弹出的选择列表将缺少本卡的描述文本，建议补充SetDescription
	e1:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e1:SetTargetRange(LOCATION_HAND,0)
	e1:SetReset(RESET_CHAIN)
	-- 将允许从手卡发动陷阱卡的场地效果e1注册给控制者tp（持续至当前连锁结束RESET_CHAIN）
	Duel.RegisterEffect(e1,tp)
end
