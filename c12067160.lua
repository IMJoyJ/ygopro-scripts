--麗しき磁律機壊
-- 效果：
-- 效果怪兽2只以上
-- 自己不能在这张卡所连接区让怪兽出现。
-- ①：这张卡所连接区的怪兽不能攻击，那些怪兽的所发动的效果无效化。
-- ②：这张卡的攻击力上升这张卡所连接区的怪兽的原本攻击力数值。
-- ③：这张卡所连接区没有怪兽存在的场合，这张卡不会被战斗以及怪兽的效果破坏。
local s,id,o=GetID()
-- 初始化「美丽的磁律机坏」的连接召唤手续、苏生限制与全部效果（注：第10行素材过滤误用通用Card.IsType而非Card.IsLinkType）
function s.initial_effect(c)
	-- 【真实缺陷 YGO318】添加连接召唤手续：需要效果怪兽2只以上；此处使用了通用谓词Card.IsType而非连接素材专用接口Card.IsLinkType，无法正确处理追加/变更连接素材类型的相关效果判定
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsType,TYPE_EFFECT),2)
	c:EnableReviveLimit()
	-- 自己不能在这张卡所连接区让怪兽出现。（通过EFFECT_MUST_USE_MZONE限制自己只能使用非本卡连接区的格子）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_MUST_USE_MZONE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetTargetRange(1,0)
	e1:SetValue(s.zonelimit)
	c:RegisterEffect(e1)
	-- ①：这张卡所连接区的怪兽不能攻击
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(s.antg)
	c:RegisterEffect(e2)
	-- ①：……那些怪兽的所发动的效果无效化。（在连锁处理开始时EVENT_CHAIN_SOLVING不入连锁地无效连接区怪兽发动的效果）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAIN_SOLVING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.discon)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
	-- ②：这张卡的攻击力上升这张卡所连接区的怪兽的原本攻击力数值。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetRange(LOCATION_MZONE)
	e4:SetValue(s.atkval)
	c:RegisterEffect(e4)
	-- ③：这张卡所连接区没有怪兽存在的场合，这张卡不会被战斗以及怪兽的效果破坏。（e5赋予战破抗性，e6克隆自e5赋予对TYPE_EFFECT效果的破坏抗性）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e5:SetValue(1)
	e5:SetCondition(s.incon)
	c:RegisterEffect(e5)
	local e6=e5:Clone()
	e6:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e6:SetValue(s.efilter)
	c:RegisterEffect(e6)
end
-- 区域限制数值计算：将双方全部怪兽区掩码0x7f007f与本卡连接区取反相与，返回自己唯一允许放置怪兽的区域掩码
function s.zonelimit(e)
	return 0x7f007f & ~e:GetHandler():GetLinkedZone()
end
-- 不能攻击目标过滤函数：判断怪兽c是否位于这张卡所连接区（GetLinkedGroup）内
function s.antg(e,c)
	return e:GetHandler():GetLinkedGroup():IsContains(c)
end
-- 效果无效条件函数：检查当前连锁发动者是否为怪兽、仍与连锁关联、位于本卡所连接区、可被本卡无效且该连锁可被无效
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	return rc and re:IsActiveType(TYPE_MONSTER) and rc:IsRelateToChain() and e:GetHandler():GetLinkedGroup():IsContains(rc)
		-- 额外判定：发动效果的怪兽可以被本效果无效化（IsCanBeDisabledByEffect）且当前连锁可被无效（IsChainDisablable）
		and rc:IsCanBeDisabledByEffect(e) and Duel.IsChainDisablable(ev)
end
-- 效果无效处理函数：提示本卡动画并无效当前连锁效果
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 显示本卡（id）的效果适用动画提示（不入连锁）
	Duel.Hint(HINT_CARD,0,id)
	-- 使编号为ev的当前连锁效果无效化
	Duel.NegateEffect(ev)
end
-- 攻击力增幅数值计算：获取本卡所连接区的全部表侧表示怪兽，返回其原本攻击力之和
function s.atkval(e,c)
	local g=e:GetHandler():GetLinkedGroup():Filter(Card.IsFaceup,nil)
	return g:GetSum(Card.GetBaseAttack)
end
-- 抗性适用条件函数：确认本卡仍为连接怪兽且所连接区没有怪兽存在（GetLinkedGroupCount()==0）
function s.incon(e)
	local c=e:GetHandler()
	return c:IsType(TYPE_LINK) and c:GetLinkedGroupCount()==0
end
-- 效果破坏抗性过滤函数：仅防御类型含TYPE_EFFECT的效果造成的破坏（注：卡文为「怪兽的效果破坏」，此处写的是TYPE_EFFECT）
function s.efilter(e,re)
	return re:IsActiveType(TYPE_EFFECT)
end
