--トリックスター・ディーヴァリディス
-- 效果：
-- 3星以下的「淘气仙星」怪兽2只
-- ①：「淘气仙星·蒂瓦丽迪丝」在自己场上只能有1只表侧表示存在。
-- ②：这张卡特殊召唤成功的场合才能发动。给与对方200伤害。
-- ③：每次对方对怪兽的召唤·特殊召唤成功发动。给与对方200伤害。
function c14365823.initial_effect(c)
	c:EnableReviveLimit()
	c:SetUniqueOnField(1,0,14365823)
	-- 设置连接召唤手续：需要2只满足c14365823.mfilter条件的怪兽（3星以下的「淘气仙星」怪兽）作为连接素材
	aux.AddLinkProcedure(c,c14365823.mfilter,2,2)
	-- ②：这张卡特殊召唤成功的场合才能发动。给与对方200伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(14365823,0))
	e1:SetCategory(CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetTarget(c14365823.damtg)
	e1:SetOperation(c14365823.damop)
	c:RegisterEffect(e1)
	-- ③：每次对方对怪兽的召唤·特殊召唤成功发动。给与对方200伤害。（e2监听召唤，e3克隆监听特殊召唤）【真实脚本缺陷/YGO402】第22行e2:SetCategory误写为CATEGORY_ATKCHANGE（复制粘贴失误），漏写了CATEGORY_DAMAGE，并随e2:Clone()一并错误传递给e3
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(14365823,0))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c14365823.damcon2)
	e2:SetTarget(c14365823.damtg)
	e2:SetOperation(c14365823.damop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- 连接素材过滤函数：检查素材作为连接素材时是否属于「淘气仙星」(0xfb)字段且等级在3星以下
function c14365823.mfilter(c)
	return c:IsLinkSetCard(0xfb) and c:IsLevelBelow(3)
end
-- ②③效果的目标与操作信息设置：将对方设为对象玩家、200设为伤害参数，并登记CATEGORY_DAMAGE操作信息
function c14365823.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为对方
	Duel.SetTargetPlayer(1-tp)
	-- 将当前连锁的对象参数设置为伤害数值200
	Duel.SetTargetParam(200)
	-- 设置当前连锁的操作信息：预计给与对方200点效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,200)
end
-- ②③效果的处理函数：读取连锁的目标玩家与参数，给与对方对应数值的效果伤害
function c14365823.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家p和伤害数值d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果伤害原因给与玩家p造成d点伤害。【真实脚本缺陷/YGO402】e2（及克隆的e3）实际执行效果伤害且damtg登记了CATEGORY_DAMAGE，但第22行e2:SetCategory误写成CATEGORY_ATKCHANGE而未包含CATEGORY_DAMAGE，导致依赖伤害分类检测的效果（如防烧血卡）或AI判定失真，应改为e2:SetCategory(CATEGORY_DAMAGE)
	Duel.Damage(p,d,REASON_EFFECT)
end
-- 触发检测过滤函数：检查怪兽是否由指定玩家召唤或特殊召唤
function c14365823.cfilter(c,tp)
	return c:IsSummonPlayer(tp)
end
-- ③效果的发动条件：检查事件卡片组eg中是否存在由对方召唤或特殊召唤的怪兽
function c14365823.damcon2(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c14365823.cfilter,1,nil,1-tp)
end
