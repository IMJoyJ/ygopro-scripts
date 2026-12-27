--ダイナミスト・レックス
-- 效果：
-- ←6 【灵摆】 6→
-- ①：只在这张卡在灵摆区域存在才有1次，可以把以这张卡以外的自己场上的「雾动机龙」卡为对象发动的效果无效。那之后，这张卡破坏。
-- 【怪兽效果】
-- ①：这张卡进行攻击的伤害步骤结束时，可以把这张卡以外的自己场上1只「雾动机龙」怪兽解放，从以下效果选择1个发动。
-- ●这张卡向对方怪兽可以继续攻击，向守备表示怪兽攻击的场合，给与攻击力超过那个守备力的数值的战斗伤害。
-- ●选对方的手卡·场上1张卡回到持有者卡组（从手卡选的场合是随机选）。那之后，这张卡的攻击力上升100。
function c63251695.initial_effect(c)
	-- 为这张卡注册灵摆属性（左右灵摆刻度6，支持灵摆区域的放置与灵摆召唤）
	aux.EnablePendulumAttribute(c)
	-- 【灵摆效果】①：只在这张卡在灵摆区域存在才有1次，可以把以这张卡以外的自己场上的「雾动机龙」卡为对象发动的效果无效。那之后，这张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(63251695,0))  --"选择效果"
	-- 【静态诊断 YGO402 - 冗余写法（无运行影响）】e2 为不入连锁的 EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS 效果，SetCategory 仅对入连锁发动的效果有意义，此处 SetCategory(CATEGORY_DISABLE) 属多余设置，可安全移除
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCondition(c63251695.negcon)
	e2:SetOperation(c63251695.negop)
	c:RegisterEffect(e2)
	-- 【怪兽效果】①：这张卡进行攻击的伤害步骤结束时，可以把这张卡以外的自己场上1只「雾动机龙」怪兽解放，从以下效果选择1个发动。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_TODECK)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DAMAGE_STEP_END)
	e3:SetCondition(c63251695.effcon)
	e3:SetCost(c63251695.effcost)
	e3:SetTarget(c63251695.efftg)
	e3:SetOperation(c63251695.effop)
	c:RegisterEffect(e3)
end
-- 定义取对象过滤辅助函数tfilter：表侧表示、字段为「雾动机龙」（0xd8）、控制者为己方且在场上的卡
function c63251695.tfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0xd8) and c:IsControler(tp) and c:IsOnField()
end
-- 灵摆效果触发条件negcon：本卡在灵摆区尚未使用过该效果（FlagEffect==0）、连锁效果属于取对象效果、对象中包含这张卡以外己方场上的「雾动机龙」卡且该连锁可被无效
function c63251695.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前正在处理的连锁ev的所有对象卡组g
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return e:GetHandler():GetFlagEffect(63251695)==0 and re:IsHasProperty(EFFECT_FLAG_CARD_TARGET)
		-- 检查对象卡组中是否存在除这张卡自身外满足tfilter条件的卡，并确认连锁ev可以被无效
		and g and g:IsExists(c63251695.tfilter,1,e:GetHandler(),tp) and Duel.IsChainDisablable(ev)
end
-- 灵摆效果处理negop：询问玩家是否适用；若适用则登记使用标记、无效对方效果并在成功无效后破坏这张卡自身
function c63251695.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 弹窗询问玩家是否适用这张卡的灵摆效果
	if Duel.SelectEffectYesNo(tp,e:GetHandler()) then
		e:GetHandler():RegisterFlagEffect(63251695,RESET_EVENT+RESETS_STANDARD,0,1)
		-- 尝试无效连锁ev的效果
		if Duel.NegateEffect(ev) then
			-- 插入时点中断BreakEffect，使「无效效果」与随后的「破坏自身」视为非同时处理
			Duel.BreakEffect()
			-- 以效果破坏（REASON_EFFECT）将位于灵摆区域的这张卡自身破坏
			Duel.Destroy(e:GetHandler(),REASON_EFFECT)
		end
	end
end
-- 怪兽效果触发条件effcon：这张卡是本次攻击的攻击怪兽且仍与战斗有关联
function c63251695.effcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断e:GetHandler()是否为Duel.GetAttacker()且仍满足IsRelateToBattle()
	return e:GetHandler()==Duel.GetAttacker() and e:GetHandler():IsRelateToBattle()
end
-- 怪兽效果发动代价effcost：解放这张卡以外的自己场上1只「雾动机龙」（0xd8）怪兽
function c63251695.effcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认己方场上存在至少1只除自身外可作为代价解放的「雾动机龙」怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsSetCard,1,e:GetHandler(),0xd8) end
	-- 让玩家从自己场上选择1只除自身外的「雾动机龙」怪兽作为解放对象
	local g=Duel.SelectReleaseGroup(tp,Card.IsSetCard,1,1,e:GetHandler(),0xd8)
	-- 以代价（REASON_COST）将所选的「雾动机龙」怪兽解放
	Duel.Release(g,REASON_COST)
end
-- 怪兽效果目标函数efftg：分别检查连击选项b1与弹回卡组选项b2的合法性，让玩家选择其一并设置对应操作信息
function c63251695.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=e:GetHandler():IsChainAttackable(0,true)
	-- 检查对方场上或手卡是否存在至少1张可以返回卡组的卡，作为选项b2的可行性判定
	local b2=Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD+LOCATION_HAND,1,nil)
	if chk==0 then return b1 or b2 end
	local opt=0
	if b1 and b2 then
		-- b1与b2均可用时，让玩家在「再次攻击」与「返回卡组」中选择1个
		opt=Duel.SelectOption(tp,aux.Stringid(63251695,2),aux.Stringid(63251695,3))  --"再次攻击/返回卡组"
	elseif b1 then
		-- 仅b1可用时，让玩家确认选项「再次攻击」
		opt=Duel.SelectOption(tp,aux.Stringid(63251695,2))  --"再次攻击"
	else
		-- 仅b2可用时，让玩家确认选项「返回卡组」（序号+1以对应opt==1）
		opt=Duel.SelectOption(tp,aux.Stringid(63251695,3))+1  --"返回卡组"
	end
	e:SetLabel(opt)
	if opt==1 then
		-- 选择弹回卡组选项时，设置操作信息CATEGORY_TODECK（不确定具体卡，目标玩家为对方，范围手卡+场上）
		Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,1-tp,LOCATION_ONFIELD+LOCATION_HAND)
	end
end
-- 怪兽效果处理effop：按e:GetLabel()执行向对方怪兽连击并赋予贯通伤害，或将对方手卡（随机）/场上1张卡弹回卡组并提升自身攻击力100
function c63251695.effop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if e:GetLabel()==0 then
		if not c:IsRelateToBattle() then return end
		-- 使这张卡可以紧接着再进行1次攻击
		Duel.ChainAttack()
		-- ●这张卡向对方怪兽可以继续攻击（注册不可被无效的EFFECT_CANNOT_DIRECT_ATTACK限制至本次连续攻击结束，使其只能攻击对方怪兽）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE+PHASE_DAMAGE_CAL)
		c:RegisterEffect(e1)
		-- 向守备表示怪兽攻击的场合，给与攻击力超过那个守备力的数值的战斗伤害。（赋予持续至本次伤害计算结束的EFFECT_PIERCE）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_PIERCE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE+PHASE_DAMAGE_CAL)
		c:RegisterEffect(e2)
	else
		-- 获取对方手卡中所有可以返回卡组的卡组g1
		local g1=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_HAND,nil)
		-- 获取对方场上所有可以返回卡组的卡组g2
		local g2=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,nil)
		local opt=0
		if g1:GetCount()>0 and g2:GetCount()>0 then
			-- 当对方手卡与场上都有可弹回的卡时，让玩家选择要从手卡还是场上选1张返回持有者卡组
			opt=Duel.SelectOption(tp,aux.Stringid(63251695,4),aux.Stringid(63251695,5))  --"对方手卡1张卡回到持有者卡组/对方场上1张卡回到持有者卡组"
		elseif g1:GetCount()>0 then
			opt=0
		elseif g2:GetCount()>0 then
			opt=1
		else
			return
		end
		local sg=nil
		if opt==0 then
			sg=g1:RandomSelect(tp,1)
		else
			-- 向玩家发送提示消息：请选择要返回卡组的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
			sg=g2:Select(tp,1,1,nil)
		end
		-- 以效果（REASON_EFFECT）将选中的卡sg返回持有者卡组并洗牌
		Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		if sg:GetFirst():IsLocation(LOCATION_DECK) and c:IsRelateToEffect(e) and c:IsFaceup() then
			-- 插入时点中断BreakEffect，使「返回卡组」与随后的「攻击力上升100」视为非同时处理
			Duel.BreakEffect()
			-- 那之后，这张卡的攻击力上升100。（赋予重置为RESET_EVENT+RESETS_STANDARD+RESET_DISABLE的EFFECT_UPDATE_ATTACK）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(100)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			c:RegisterEffect(e1)
		end
	end
end
