--光天のマハー・ヴァイロ
-- 效果：
-- ①：这张卡得到这张卡的装备卡数量的以下效果。
-- ●1张以上：这张卡的攻击力上升这张卡的装备卡数量×1000。
-- ●2张以上：对方在战斗阶段中不能把怪兽的效果发动。
-- ●3张以上：这张卡为对象的对方的效果发动时，把自己场上1张装备卡送去墓地才能发动。那个效果无效。
-- ●4张以上：对方在战斗阶段中不能把卡的效果发动。
-- ●5张以上：这张卡给与对方的战斗伤害变成2倍。
function c45796834.initial_effect(c)
	-- ①：这张卡得到这张卡的装备卡数量的以下效果。●1张以上：这张卡的攻击力上升这张卡的装备卡数量×1000。（以Label=1共用eqcon判定装备数量）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetLabel(1)
	e1:SetCondition(c45796834.eqcon)
	e1:SetValue(c45796834.atkval)
	c:RegisterEffect(e1)
	-- ●2张以上：对方在战斗阶段中不能把怪兽的效果发动。（以Label=2共用eqcon判定装备数量及战斗阶段）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_ACTIVATE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,1)
	e2:SetLabel(2)
	e2:SetCondition(c45796834.eqcon)
	e2:SetValue(c45796834.actlimit)
	c:RegisterEffect(e2)
	-- ●3张以上：这张卡为对象的对方的效果发动时，把自己场上1张装备卡送去墓地才能发动。那个效果无效。（二速诱发即时效果，以Label=3共用eqcon）
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetLabel(3)
	e3:SetCondition(c45796834.eqcon)
	e3:SetCost(c45796834.negcost)
	e3:SetTarget(c45796834.negtg)
	e3:SetOperation(c45796834.negop)
	c:RegisterEffect(e3)
	-- ●4张以上：对方在战斗阶段中不能把卡的效果发动。（以Label=4共用eqcon判定装备数量及战斗阶段）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCode(EFFECT_CANNOT_ACTIVATE)
	e4:SetTargetRange(0,1)
	e4:SetLabel(4)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(c45796834.eqcon)
	e4:SetValue(1)
	c:RegisterEffect(e4)
	-- ●5张以上：这张卡给与对方的战斗伤害变成2倍。（以Label=5共用eqcon判定装备数量）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
	e5:SetLabel(5)
	e5:SetCondition(c45796834.eqcon)
	-- 设置战斗伤害变更值：将这张卡给予对方(1)的战斗伤害变为2倍(DOUBLE_DAMAGE)
	e5:SetValue(aux.ChangeBattleDamage(1,DOUBLE_DAMAGE))
	c:RegisterEffect(e5)
end
-- 五个效果共用的条件函数：先按各效果Label校验装备卡数量，再按Label区分战斗阶段(2/4)、取对象连锁无效(3)或其他永续效果(1/5)
function c45796834.eqcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local lab=e:GetLabel()
	if c:GetEquipCount()<lab then return false end
	if (lab==2 or lab==4) then
		-- 对于Label为2或4的效果，检查当前阶段是否处于战斗阶段内（PHASE_BATTLE_START至PHASE_BATTLE）
		return Duel.GetCurrentPhase()>=PHASE_BATTLE_START and Duel.GetCurrentPhase()<=PHASE_BATTLE
	elseif lab==3 then
		-- 【静态分析误报(YGO315)】虽然e1/e2/e4/e5为非发动型永续效果，但函数内通过e:GetLabel()区分分支，仅e3(EFFECT_TYPE_QUICK_O+EVENT_CHAINING发动型效果)会进入lab==3分支并读取rp/tp/re/ev；按ocgcore/effect.cpp:469-477此时会完整传入8个参数，运行时有效
		if rp==tp or c:IsStatus(STATUS_BATTLE_DESTROYED) or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then
			return false
		end
		-- 获取触发连锁(ev)的所有对象卡片组
		local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
		-- 确认该连锁的对象卡片组包含这张卡本身，且该连锁效果可以被无效
		return g and g:IsContains(c) and Duel.IsChainDisablable(ev)
	else
		return true
	end
end
-- ●1张以上效果的攻击力增益计算：这张卡的装备卡数量×1000
function c45796834.atkval(e,c)
	return c:GetEquipCount()*1000
end
-- ●2张以上效果的发动限制判定：禁止对方发动怪兽效果(TYPE_MONSTER)
function c45796834.actlimit(e,re,rp)
	return re:IsActiveType(TYPE_MONSTER)
end
-- ●3张以上效果的代价过滤：自己魔陷区内表侧表示或正装备着怪兽、属于装备卡且能作为代价送去墓地的卡
function c45796834.negfilter(c)
	return (c:IsFaceup() or c:GetEquipTarget()) and c:IsType(TYPE_EQUIP) and c:IsAbleToGraveAsCost()
end
-- ●3张以上效果的代价：检查并从自己魔法与陷阱区域选1张装备卡送去墓地
function c45796834.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价可行性检测：确认自己魔陷区至少存在1张符合negfilter的装备卡
	if chk==0 then return Duel.IsExistingMatchingCard(c45796834.negfilter,tp,LOCATION_SZONE,0,1,nil) end
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己魔法与陷阱区域选择1张符合negfilter的装备卡
	local g=Duel.SelectMatchingCard(tp,c45796834.negfilter,tp,LOCATION_SZONE,0,1,1,nil)
	-- 将选择的装备卡以代价原因(REASON_COST)送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- ●3张以上效果的目标与操作信息登记：设置使对方触发连锁(eg)效果无效的操作信息
function c45796834.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记本次连锁将使触发效果(eg)无效的CATEGORY_DISABLE操作信息
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- ●3张以上效果的处理：使引发本次连锁的对方效果无效
function c45796834.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 使编号为ev的连锁效果无效
	Duel.NegateEffect(ev)
end
