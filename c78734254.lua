--N・マリン・ドルフィン
-- 效果：
-- 这个卡名在规则上也当作「新空间侠·水波海豚」使用。这张卡用「新空间侠界限」的效果才能特殊召唤。
-- ①：1回合1次，丢弃1张手卡才能发动。把对方手卡确认，从那之中选1只怪兽。持有选的怪兽的攻击力以上的攻击力的怪兽在自己场上存在的场合，选的怪兽破坏，给与对方500伤害。
function c78734254.initial_effect(c)
	-- 记录卡名关联：声明此卡效果文本/规则上记载了「新空间侠·水波海豚」(17955766)。
	aux.AddCodeList(c,17955766)
	c:EnableReviveLimit()
	-- 这张卡用「新空间侠界限」的效果才能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- ①：1回合1次，丢弃1张手卡才能发动。把对方手卡确认，从那之中选1只怪兽。持有选的怪兽的攻击力以上的攻击力的怪兽在自己场上存在的场合，选的怪兽破坏，给与对方500伤害。（注意：该效果漏设e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)，详见第16、17条。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(78734254,0))  --"确认手卡"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCost(c78734254.cost)
	e2:SetTarget(c78734254.target)
	e2:SetOperation(c78734254.activate)
	c:RegisterEffect(e2)
	-- 这个卡名在规则上也当作「新空间侠·水波海豚」使用。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e4:SetCode(EFFECT_ADD_CODE)
	e4:SetValue(17955766)
	c:RegisterEffect(e4)
end
-- ①效果的发动代价函数：检查并丢弃1张自己的手卡。
function c78734254.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少1张可以丢弃的卡片。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 选择并丢弃1张自己的手卡作为发动代价（REASON_COST+REASON_DISCARD）。
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- ①效果的发动目标检查函数：只要对方至少有1张手卡即可发动。
function c78734254.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方手卡数量是否大于0。
	if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0 end
end
-- 攻击力比较筛选函数：判断场上卡片是否为表侧表示且攻击力在指定值atk以上。
function c78734254.filter(c,atk)
	return c:IsFaceup() and c:IsAttackAbove(atk)
end
-- ①效果的结算函数：确认对方全部手卡，从中选1只怪兽；若该怪兽有确定攻击力且自己场上存在攻击力不低于它的表侧怪兽，则破坏该怪兽并给与对方500伤害，最后洗切对方手卡。
function c78734254.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方手卡中的所有卡片组成卡片组。
	local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
	if g:GetCount()>0 then
		-- 将对方全部手卡展示给发动玩家确认。
		Duel.ConfirmCards(tp,g)
		-- 向发动玩家显示选择提示：提示选择要确认/处理的对方手卡怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(78734254,1))
		local tg=g:FilterSelect(tp,Card.IsType,1,1,nil,TYPE_MONSTER)
		local tc=tg:GetFirst()
		if tc then
			local atk=tc:GetAttack()
			-- 判断选中的怪兽攻击力非问号（>=0），且自己场上存在攻击力在其以上的表侧表示怪兽。
			if tc:IsAttackAbove(0) and Duel.IsExistingMatchingCard(c78734254.filter,tp,LOCATION_MZONE,0,1,nil,atk) then
				-- 【脚本缺陷/YGO402】破坏对方手卡中选中的那只怪兽；但e2注册时漏设了SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)，导致依赖分类检测的效果（如星尘龙等对应破坏效果的连锁判定）无法正确识别该效果包含破坏处理。应在e2注册时补全e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)。
				Duel.Destroy(tc,REASON_EFFECT)
				-- 【脚本缺陷/YGO402】给与对方500点效果伤害；但e2注册时漏设了SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)，导致依赖分类检测的效果（如物质龙等对应效果伤害的连锁判定）无法正确识别该效果包含伤害处理。应在e2注册时补全e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)。
				Duel.Damage(1-tp,500,REASON_EFFECT)
			end
		end
		-- 手动洗切对方手卡。
		Duel.ShuffleHand(1-tp)
	end
end
