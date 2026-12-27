--聖天樹の開花
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这个卡名的②的效果1回合只能使用1次。
-- ①：作为这张卡的发动时的效果处理，自己场上有连接4以上的植物族连接怪兽存在的场合，对方场上的全部表侧表示怪兽的效果无效化。
-- ②：自己的植物族连接怪兽进行战斗的伤害计算时才能发动。那只怪兽的攻击力直到回合结束时上升那所连接区的怪兽的攻击力的合计数值。
function c54340229.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：作为这张卡的发动时的效果处理，自己场上有连接4以上的植物族连接怪兽存在的场合，对方场上的全部表侧表示怪兽的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCountLimit(1,54340229+EFFECT_COUNT_CODE_OATH)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c54340229.acttg)
	e1:SetOperation(c54340229.actop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己的植物族连接怪兽进行战斗的伤害计算时才能发动。那只怪兽的攻击力直到回合结束时上升那所连接区的怪兽的攻击力的合计数值。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(54340229,0))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,54340230)
	e2:SetCondition(c54340229.atkcon)
	e2:SetTarget(c54340229.atktg)
	e2:SetOperation(c54340229.atkop)
	c:RegisterEffect(e2)
end
-- 定义筛选条件：连接4以上的植物族连接怪兽
function c54340229.lkfilter(c)
	return c:IsRace(RACE_PLANT) and c:IsType(TYPE_LINK) and c:IsLinkAbove(4)
end
-- 效果①的target函数：作为发动时的效果处理，可空发；若自己场上有连接4以上的植物族连接怪兽，则设置对方场上可被无效的表侧怪兽的效果无效化操作信息
function c54340229.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 判断自己场上是否存在连接4以上的植物族连接怪兽
	if Duel.IsExistingMatchingCard(c54340229.lkfilter,tp,LOCATION_MZONE,0,1,nil) then
		-- 获取对方场上全部表侧表示且未被无效的效果怪兽组
		local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,nil)
		-- 设置当前连锁的CATEGORY_DISABLE操作信息，对象为g、数量为g的卡数
		Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,g:GetCount(),0,0)
	end
end
-- 效果①的operation函数：处理时若自己场上有连接4以上的植物族连接怪兽，则将对方场上全部可被无效的表侧表示怪兽的效果无效化
function c54340229.actop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次确认自己场上是否存在连接4以上的植物族连接怪兽
	if Duel.IsExistingMatchingCard(c54340229.lkfilter,tp,LOCATION_MZONE,0,1,nil) then
		-- 获取对方场上全部表侧表示且未被无效的效果怪兽组
		local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,nil)
		local tc=g:GetFirst()
		while tc do
			-- 使和目标怪兽tc有关的连锁效果无效化（里侧表示时重置）
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			-- 对方场上的全部表侧表示怪兽的效果无效化（注册EFFECT_DISABLE）
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			-- 对方场上的全部表侧表示怪兽的效果无效化（注册EFFECT_DISABLE_EFFECT，但缺少SetValue(RESET_TURN_SET)）
			local e2=Effect.CreateEffect(e:GetHandler())
			e2:SetType(EFFECT_TYPE_SINGLE)
			-- 【真实脚本缺陷/YGO307】e2(EFFECT_DISABLE_EFFECT)缺少e2:SetValue(RESET_TURN_SET)。据ocgcore源码(processor.cpp:2060-2067、4109-4115)，引擎创建连锁无效效果negeff时将reset_flag设为RESET_EVENT|deffect->get_value()；未设置时value为0，怪兽发动效果并关联连锁后若被变为里侧表示，negeff不会随RESET_TURN_SET重置而错误维持无效状态。应补上e2:SetValue(RESET_TURN_SET)。
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e2)
			tc=g:GetNext()
		end
	end
end
-- 效果②的condition函数：判断自己参与当前战斗的怪兽是否为植物族连接怪兽
function c54340229.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己正处于战斗中的怪兽tc（无则可能为nil）
	local tc=Duel.GetBattleMonster(tp)
	return tc and tc:IsRace(RACE_PLANT) and tc:IsType(TYPE_LINK)
end
-- 效果②的target函数：检查该战斗怪兽所连接区的表侧怪兽数量及攻击力合计是否大于0（注：未对tc判空，正常发动时因condition已确认存在通常安全）
function c54340229.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己正处于战斗中的怪兽tc
	local tc=Duel.GetBattleMonster(tp)
	local lg=tc:GetLinkedGroup():Filter(Card.IsFaceup,nil)
	if chk==0 then return #lg>0 and lg:GetSum(Card.GetAttack)>0 end
end
-- 效果②的operation函数：让参与战斗的自己怪兽攻击力直到回合结束时上升其所连接区表侧表示怪兽的攻击力合计数值（存在tc未判空隐患）
function c54340229.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己正处于战斗中的怪兽tc（若在连锁中离场或易主则返回nil）
	local tc=Duel.GetBattleMonster(tp)
	-- 【真实脚本缺陷/YGO330】Duel.GetBattleMonster(tp)返回值tc未判空即调用tc:IsRelateToBattle()；在可连锁效果处理期间，若战斗怪兽离场或控制权变更，tc为nil，直接执行not tc:IsRelateToBattle()会触发Lua attempt to index a nil value运行时崩溃。应改为if not tc or not tc:IsRelateToBattle() then return end。
	if not tc:IsRelateToBattle() then return end
	local lg=tc:GetLinkedGroup():Filter(Card.IsFaceup,nil)
	-- 那只怪兽的攻击力直到回合结束时上升那所连接区的怪兽的攻击力的合计数值。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(lg:GetSum(Card.GetAttack))
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	tc:RegisterEffect(e1)
end
