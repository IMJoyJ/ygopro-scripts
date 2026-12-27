--時の女神の悪戯
-- 效果：
-- 这张卡不能连锁发动，不能对应这张卡的发动让魔法·陷阱·怪兽的效果发动。
-- ①：自己场上的怪兽只有「女武神」怪兽的场合，自己战斗阶段结束时才能发动。这张卡送去墓地。把回合跳到下次的自己回合的战斗阶段开始时。直到那个回合的结束时自己不能把「时间女神的恶作剧」发动。
function c92182447.initial_effect(c)
	-- 这张卡不能连锁发动，不能对应这张卡的发动让魔法·陷阱·怪兽的效果发动。①：自己场上的怪兽只有「女武神」怪兽的场合，自己战斗阶段结束时才能发动。这张卡送去墓地。把回合跳到下次的自己回合的战斗阶段开始时。直到那个回合的结束时自己不能把「时间女神的恶作剧」发动。（缺陷：e1 漏设 SetCategory(CATEGORY_TOGRAVE)，见第32行诊断）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_BATTLE_END)
	e1:SetCondition(c92182447.condition)
	e1:SetTarget(c92182447.target)
	e1:SetOperation(c92182447.activate)
	c:RegisterEffect(e1)
end
-- 过滤条件：检查卡片是否是表侧表示的「女武神」（0x122）怪兽
function c92182447.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x122)
end
-- 发动条件：必须没有正在处理的连锁（不能连锁发动）、处于自己战斗阶段，且自己场上有怪兽且全部是表侧表示「女武神」怪兽
function c92182447.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前连锁数为 0、当前阶段为战斗阶段且当前回合玩家为自己 tp
	if Duel.GetCurrentChain()>0 or Duel.GetCurrentPhase()~=PHASE_BATTLE or Duel.GetTurnPlayer()~=tp then return false end
	-- 获取自己怪兽区中的所有怪兽组 g
	local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
	return g:GetCount()>0 and g:FilterCount(c92182447.cfilter,nil)==g:GetCount()
end
-- 发动时处理：直接通过合法性检查，并禁止双方对应这张卡的发动再连锁任何效果
function c92182447.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 设置连锁限制为 aux.FALSE，禁止双方对应此卡的发动连锁发动魔法·陷阱·怪兽的效果
		Duel.SetChainLimit(aux.FALSE)
	end
end
-- 效果处理：若此卡仍与效果关联则送去墓地，跳过当前剩余阶段、跳过对方回合、跳过下次自己回合的抽卡/准备/主要1阶段，并施加禁止再次发动同名卡的誓约限制
function c92182447.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 【真实缺陷 YGO402】发动型效果 e1 按卡文在效果处理时执行 Duel.SendtoGrave(c,REASON_EFFECT) 将本卡送去墓地，但 initial_effect 未设置 e1:SetCategory(CATEGORY_TOGRAVE)（target 中也未声明对应 SetOperationInfo），会影响依赖 IsHasCategory(CATEGORY_TOGRAVE) 的判定（因本卡禁止连锁发动，常规影响较小）。
		Duel.SendtoGrave(c,REASON_EFFECT)
	end
	-- 跳过自己本回合剩余的战斗阶段，直到本回合结束阶段重置
	Duel.SkipPhase(tp,PHASE_BATTLE,RESET_PHASE+PHASE_END,1)
	-- 跳过自己本回合的主要阶段 2，直到本回合结束阶段重置
	Duel.SkipPhase(tp,PHASE_MAIN2,RESET_PHASE+PHASE_END,1)
	-- 跳过自己本回合的结束阶段，直到本回合结束阶段重置
	Duel.SkipPhase(tp,PHASE_END,RESET_PHASE+PHASE_END,1)
	-- 跳过下次的对方整个回合
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_SKIP_TURN)
	e1:SetTargetRange(0,1)
	e1:SetReset(RESET_PHASE+PHASE_END+RESET_OPPO_TURN)
	-- 为玩家 tp 注册跳过对方下一整个回合的全局效果 e1
	Duel.RegisterEffect(e1,tp)
	-- 跳过下次自己回合的抽卡阶段
	Duel.SkipPhase(tp,PHASE_DRAW,RESET_PHASE+PHASE_END,2)
	-- 跳过下次自己回合的准备阶段
	Duel.SkipPhase(tp,PHASE_STANDBY,RESET_PHASE+PHASE_END,2)
	-- 跳过下次自己回合的主要阶段 1
	Duel.SkipPhase(tp,PHASE_MAIN1,RESET_PHASE+PHASE_END,2)
	-- 防止在跳过主要阶段 1 后直接进入结束阶段，确保回合直接进入下次自己回合的战斗阶段开始时
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_EP)
	e2:SetTargetRange(1,0)
	e2:SetReset(RESET_PHASE+PHASE_MAIN1+RESET_SELF_TURN)
	-- 为玩家 tp 注册禁止进入结束阶段的全局效果 e2（持续至下次自己回合的主要阶段 1 结束）
	Duel.RegisterEffect(e2,tp)
	-- 直到那个回合的结束时自己不能把「时间女神的恶作剧」发动。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e3:SetCode(EFFECT_CANNOT_ACTIVATE)
	e3:SetTargetRange(1,0)
	e3:SetValue(c92182447.aclimit)
	e3:SetReset(RESET_PHASE+PHASE_END,3)
	-- 为玩家 tp 注册禁止发动「时间女神的恶作剧」的全局誓约效果 e3（持续 3 个结束阶段后重置）
	Duel.RegisterEffect(e3,tp)
end
-- 发动限制过滤函数：禁止玩家再次发动卡号为 92182447（时间女神的恶作剧）的卡片
function c92182447.aclimit(e,re,tp)
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:GetHandler():IsCode(92182447)
end
