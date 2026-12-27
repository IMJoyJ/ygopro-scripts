--スピリット・フォース
-- 效果：
-- 对方回合的战斗伤害计算时才能发动。那次战斗发生的对自己的战斗伤害变成0。那之后，可以把自己墓地存在的1只守备力1500以下的战士族调整加入手卡。
function c16674846.initial_effect(c)
	-- 对方回合的战斗伤害计算时才能发动。那次战斗发生的对自己的战斗伤害变成0。那之后，可以把自己墓地存在的1只守备力1500以下的战士族调整加入手卡。【缺陷】e1未调用SetCategory，漏写了CATEGORY_TOHAND，与第31行实际执行的Duel.SendtoHand不一致，会导致按分类检测从墓地回手效果的判定漏判
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e1:SetCondition(c16674846.condition)
	e1:SetOperation(c16674846.operation)
	c:RegisterEffect(e1)
end
-- 发动条件：当前是对方回合且本次战斗会对自己造成大于0的战斗伤害
function c16674846.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家不是自己且自己预计受到的战斗伤害大于0
	return Duel.GetTurnPlayer()~=tp and Duel.GetBattleDamage(tp)>0
end
-- 墓地回收筛选器：判定卡是否为守备力1500以下且可加入手卡的战士族调整怪兽
function c16674846.filter(c)
	return c:IsDefenseBelow(1500) and c:IsType(TYPE_TUNER) and c:IsRace(RACE_WARRIOR)
		and c:IsAbleToHand()
end
-- 效果处理：注册伤害步骤内免除自己战斗伤害的临时玩家效果，然后询问玩家是否从墓地（经王谷过滤）选1只守备力1500以下的战士族调整加入手卡
function c16674846.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 那次战斗发生的对自己的战斗伤害变成0。那之后，可以把自己墓地存在的1只守备力1500以下的战士族调整加入手卡。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_DAMAGE)
	-- 向自己注册本次伤害步骤期间内生效的避免战斗伤害效果
	Duel.RegisterEffect(e1,tp)
	-- 获取自己墓地中经王家长眠之谷过滤后仍可回收的守备力1500以下的战士族调整怪兽组
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c16674846.filter),tp,LOCATION_GRAVE,0,nil)
	-- 若存在合法可回收怪兽，询问玩家是否发动可选的墓地回手处理
	if g:GetCount()~=0 and Duel.SelectYesNo(tp,aux.Stringid(16674846,0)) then  --"是否要把墓地的1只守备力1500以下的战士族调整加入手卡？"
		-- 向玩家发送提示消息：请选择要加入手牌的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将选中的墓地怪兽以效果原因加入手卡。【缺陷】e1未设置SetCategory（缺少CATEGORY_TOHAND），虽然回手是选发分支，但属于发动型效果实际包含的回收处理，漏标CATEGORY_TOHAND会影响相关分类检测
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		-- 向对方玩家展示确认刚刚从墓地加入手卡的怪兽
		Duel.ConfirmCards(1-tp,sg)
	end
end
