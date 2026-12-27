--N・アクア・ドルフィン
-- 效果：
-- ①：1回合1次，丢弃1张手卡才能发动。把对方手卡确认，从那之中选1只怪兽。持有选的怪兽的攻击力以上的攻击力的怪兽在自己场上存在的场合，选的怪兽破坏，给与对方500伤害。那以外的场合，自己受到500伤害。
function c17955766.initial_effect(c)
	-- ①：1回合1次，丢弃1张手卡才能发动。把对方手卡确认，选那之内的1只怪兽。持有选的怪兽的攻击力以上的攻击力的怪兽在自己场上存在的场合，选的怪兽破坏，给与对方500伤害。那以外的场合，自己受到500伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(17955766,0))  --"确认手卡"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c17955766.cost)
	e1:SetTarget(c17955766.target)
	e1:SetOperation(c17955766.activate)
	c:RegisterEffect(e1)
end
-- ①效果的发动代价检查与支付：检查手卡是否有可丢弃的卡，并丢弃1张手卡作为代价。
function c17955766.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少1张可以丢弃的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 让玩家选择并丢弃1张手卡作为发动代价（REASON_COST+REASON_DISCARD）。
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- ①效果的发动检查：确认对方手卡数量大于0。（注意：脚本未为 e1 设置 SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)。）
function c17955766.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方手卡数量是否大于0。
	if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0 end
end
-- 过滤器：筛选表侧表示且攻击力在指定数值 atk 以上的怪兽。
function c17955766.filter(c,atk)
	return c:IsFaceup() and c:IsAttackAbove(atk)
end
-- ①效果处理：确认对方手卡并选1只怪兽；若自己场上有表侧表示且攻击力大于等于该怪兽攻击力的怪兽，则破坏该怪兽并给对方500伤害，否则自己受到500伤害，最后洗切对方手卡。
function c17955766.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方全部手卡组成的卡片组 g。
	local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
	if g:GetCount()>0 then
		-- 向自己玩家（tp）公开确认对方手卡 g。
		Duel.ConfirmCards(tp,g)
		-- 向自己玩家发送选择一张对方手卡中怪兽卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(17955766,1))  --"请选择一张怪兽卡"
		local tg=g:FilterSelect(tp,Card.IsType,1,1,nil,TYPE_MONSTER)
		local tc=tg:GetFirst()
		if tc then
			-- 检查所选怪兽攻击力是否在0以上（排除「？」攻击力等异常值）且自己怪兽区存在表侧表示、攻击力在其以上的怪兽。
			if tc:IsAttackAbove(0) and Duel.IsExistingMatchingCard(c17955766.filter,tp,LOCATION_MZONE,0,1,nil,tc:GetAttack()) then
				-- 以效果原因破坏所选的对方手卡怪兽 tc。（脚本缺陷/YGO402：效果 e1 未调用 SetCategory，缺少 CATEGORY_DESTROY；因是否破坏在结算时才确定，target 中也未声明对应操作信息。）
				Duel.Destroy(tc,REASON_EFFECT)
				-- 以效果原因给对方（1-tp）造成500点伤害。（脚本缺陷/YGO402：效果 e1 未调用 SetCategory，缺少 CATEGORY_DAMAGE；因双方伤害分支在结算时才确定，target 中也未声明对应操作信息。）
				Duel.Damage(1-tp,500,REASON_EFFECT)
			else
				-- 未满足破坏条件时，以效果原因给自己（tp）造成500点伤害。
				Duel.Damage(tp,500,REASON_EFFECT)
			end
		end
		-- 手动洗切对方（1-tp）的手卡。
		Duel.ShuffleHand(1-tp)
	end
end
