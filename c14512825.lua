--カボチャの馬車
-- 效果：
-- ①：只要这张卡在怪兽区域存在，自己的「灰姑娘」可以直接攻击。
-- ②：只要这张卡在怪兽区域存在，自己场上的「急流山的金宫」不会被效果破坏，不会成为对方的效果的对象。
function c14512825.initial_effect(c)
	-- 注册卡名记述关联：记录这张卡的效果文本中记述了「急流山的金宫」（72283691）
	aux.AddCodeList(c,72283691)
	-- ①：只要这张卡在怪兽区域存在，自己的「灰姑娘」可以直接攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_DIRECT_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	-- 设置①效果的适用对象为卡号 78527720（「灰姑娘」）的自己怪兽
	e1:SetTarget(aux.TargetBoolFunction(Card.IsCode,78527720))
	c:RegisterEffect(e1)
	-- ②：只要这张卡在怪兽区域存在，自己场上的「急流山的金宫」不会被效果破坏，不会成为对方的效果的对象。（注意：e2 缺少 EFFECT_FLAG_IGNORE_IMMUNE）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	-- 【真实脚本缺陷/YGO317】取对象抗性效果 e2 (EFFECT_CANNOT_BE_EFFECT_TARGET) 缺少 e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)；在 ocgcore 的 card::is_capable_be_effect_target 中该抗性通过 filter_effect 收集，若「急流山的金宫」受到全抗（不受效果影响）保护，缺少该标志将导致此取对象抗性无法正常对其适用
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_ONFIELD,0)
	e2:SetTarget(c14512825.indtg)
	-- 设置取对象抗性的适用范围为对方玩家发动的效果（aux.tgoval 排除自己发动的效果）
	e2:SetValue(aux.tgoval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e3:SetValue(1)
	c:RegisterEffect(e3)
end
-- ②效果（e2/e3）的适用对象过滤函数：判定卡片是否为表侧表示的「急流山的金宫」（72283691）
function c14512825.indtg(e,c)
	return c:IsFaceup() and c:IsCode(72283691)
end
