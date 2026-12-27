--クリアー・レイジ・ゴーレム
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡召唤·特殊召唤的场合才能发动。这个回合中，有「清透世界」的卡名记述的自己怪兽可以直接攻击。
-- ②：只要这张卡在怪兽区域存在，「清透世界」的效果对自己不适用。
-- ③：这张卡给与对方战斗伤害时才能发动。给与对方为对方手卡数量×300伤害。
local s,id,o=GetID()
-- 注册卡片效果：登记卡名记述「清透世界」(33900648)；e1/e2为召唤·特殊召唤时使记述「清透世界」的自己怪兽可直接攻击的诱发选发效果，e3为使「清透世界」效果对自己不适用的永续效果，e4为给与对方战斗伤害时按对方手卡数×300造成效果伤害的诱发选发效果
function s.initial_effect(c)
	-- 记录这张卡的效果文本中记述了卡号33900648（「清透世界」）
	aux.AddCodeList(c,33900648)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡召唤·特殊召唤的场合才能发动。这个回合中，有「清透世界」的卡名记述的自己怪兽可以直接攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.atkcon)
	e1:SetOperation(s.atkop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：只要这张卡在怪兽区域存在，「清透世界」的效果对自己不适用。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(1,0)
	e3:SetCode(97811903)
	c:RegisterEffect(e3)
	-- ③：这张卡给与对方战斗伤害时才能发动。给与对方为对方手卡数量×300伤害。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_BATTLE_DAMAGE)
	e4:SetCondition(s.damcon)
	e4:SetTarget(s.damtg)
	e4:SetOperation(s.damop)
	c:RegisterEffect(e4)
end
-- 效果e1/e2的发动条件：检查回合玩家当前是否能够进入战斗阶段
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否能够进入战斗阶段（无法进入战斗阶段则不能发动可直接攻击的效果）
	return Duel.IsAbleToEnterBP()
end
-- 效果e1/e2的处理函数：注册一个持续至回合结束的场地影响效果，赋予自己场上记述「清透世界」的怪兽直接攻击能力
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合中，有「清透世界」的卡名记述的自己怪兽可以直接攻击。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_DIRECT_ATTACK)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.atktg)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将新创建的直接攻击效果e1注册为玩家tp受到的全局场地效果
	Duel.RegisterEffect(e1,tp)
end
-- 直接攻击效果的目标过滤函数：限定受影响的怪兽必须记述了「清透世界」(33900648)
function s.atktg(e,c)
	-- 检查怪兽c的效果文本中是否记载了卡号33900648（「清透世界」）
	return aux.IsCodeListed(c,33900648)
end
-- 效果e4的触发条件：检查受到战斗伤害的玩家ep是否为对方（ep~=tp）
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp
end
-- 效果e4的对象与操作信息函数：检查对方手卡数量大于0，设置对方为对象玩家并登记伤害操作信息（注：e4注册时漏写了SetCategory(CATEGORY_DAMAGE)，且未设EFFECT_FLAG_PLAYER_TARGET）
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方（1-tp）手卡数量是否大于0
	if chk==0 then return Duel.GetFieldGroupCount(1-tp,LOCATION_HAND,0)>0 end
	-- 将当前连锁的对象玩家设置为对方（1-tp）
	Duel.SetTargetPlayer(1-tp)
	-- 设置操作信息：预计给与对方（1-tp）对方当前手卡数量×300的效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,Duel.GetFieldGroupCount(1-tp,LOCATION_HAND,0)*300)
end
-- 效果e4的处理函数：读取对象玩家p，以效果伤害原因给与对方其当前手卡数量×300的伤害
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中读取发动时设置的对象玩家p（对方）
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- [真实缺陷/YGO402] 以效果伤害原因给与对象玩家其当前手卡数量×300的伤害；但效果e4完全未调用SetCategory（缺少CATEGORY_DAMAGE），尽管damtg已设置CATEGORY_DAMAGE的SetOperationInfo，仍可能导致依赖Effect:GetCategory()检测伤害分类的卡片或AI无法识别本效果。正确做法是在e4注册时补充e4:SetCategory(CATEGORY_DAMAGE)
	Duel.Damage(p,Duel.GetFieldGroupCount(p,LOCATION_HAND,0)*300,REASON_EFFECT)
end
