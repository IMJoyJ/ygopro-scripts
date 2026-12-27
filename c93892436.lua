--EMブランコブラ
-- 效果：
-- ←2 【灵摆】 2→
-- ①：1回合1次，自己怪兽给与对方战斗伤害时才能发动。对方卡组最上面的卡送去墓地。
-- 【怪兽效果】
-- ①：这张卡可以直接攻击。
-- ②：这张卡攻击的场合，战斗阶段结束时变成守备表示。
function c93892436.initial_effect(c)
	-- 为这张灵摆怪兽注册灵摆属性（包括灵摆召唤以及在灵摆区作为魔法卡发动的基础效果）
	aux.EnablePendulumAttribute(c)
	-- 【灵摆】①：1回合1次，自己怪兽给与对方战斗伤害时才能发动。对方卡组最上面的卡送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(93892436,0))
	e1:SetCategory(CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BATTLE_DAMAGE)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c93892436.ddescon)
	e1:SetTarget(c93892436.ddestg)
	e1:SetOperation(c93892436.ddesop)
	c:RegisterEffect(e1)
	-- 【怪兽效果】①：这张卡可以直接攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_DIRECT_ATTACK)
	c:RegisterEffect(e2)
	-- 【怪兽效果】②：这张卡攻击的场合，战斗阶段结束时变成守备表示。（注：第26行SetCategory为无实际作用的冗余设置，详见对应注释）
	local e3=Effect.CreateEffect(c)
	-- 【冗余提示 YGO402（非实战缺陷）】e3是不入连锁的EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS效果，SetCategory仅用于入连锁效果的分类检测，在此无实际规则效果；属无害冗余写法，建议移除以保持规范
	e3:SetCategory(CATEGORY_POSITION)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e3:SetCountLimit(1)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c93892436.poscon)
	e3:SetOperation(c93892436.posop)
	c:RegisterEffect(e3)
end
-- 灵摆效果①的发动条件：受到战斗伤害的玩家不是自己（ep~=tp）且造成战斗伤害的怪兽控制者是自己（eg:GetFirst():IsControler(tp)）
function c93892436.ddescon(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp and eg:GetFirst():IsControler(tp)
end
-- 灵摆效果①的发动检测函数：检查对方是否能够将卡组最上端1张卡送去墓地，并设置对应的操作信息
function c93892436.ddestg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查对方玩家是否可以把卡组最上面的1张卡送去墓地
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(1-tp,1) end
	-- 声明当前连锁的操作信息：将对方卡组最上端1张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,0,0,1-tp,1)
end
-- 灵摆效果①的处理函数：将对方卡组最上面的1张卡以效果原因送去墓地
function c93892436.ddesop(e,tp,eg,ep,ev,re,r,rp)
	-- 对方卡组最上面的1张卡因效果原因送去墓地
	Duel.DiscardDeck(1-tp,1,REASON_EFFECT)
end
-- 怪兽效果②的触发条件：检查这张卡本回合攻击次数是否大于0
function c93892436.poscon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetAttackedCount()>0
end
-- 怪兽效果②的处理函数：若这张卡处于攻击表示，则将其变为表侧守备表示
function c93892436.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsAttackPos() then
		-- 将这张卡变为表侧守备表示
		Duel.ChangePosition(c,POS_FACEUP_DEFENSE)
	end
end
