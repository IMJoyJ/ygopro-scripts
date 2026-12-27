--RR－レディネス
-- 效果：
-- ①：这个回合，自己场上的「急袭猛禽」怪兽不会被战斗破坏。
-- ②：自己墓地有「急袭猛禽」怪兽存在的场合把墓地的这张卡除外才能发动。这个回合，自己受到的全部伤害变成0。
function c21648584.initial_effect(c)
	-- ①：这个回合，自己场上的「急袭猛禽」怪兽不会被战斗破坏。（注：脚本未加aux.bpcon，详见第10行诊断）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetOperation(c21648584.activate)
	-- [真实缺陷/YGO400] 缺少进入战阶与阶段限制条件：e1仅施加持续至回合结束的「不会被战斗破坏」效果（EFFECT_INDESTRUCTABLE_BATTLE），却未设置 SetCondition(aux.bpcon)，导致按 OCG 裁定本应在无法进入战斗阶段的回合（先攻第1回合、跳过战阶）及主要阶段2/结束阶段禁止空发时仍可违规发动；另据官方 FAQ 21648584，已适用另一张「急袭猛禽-战备」的①效果时也不能再次发动，脚本亦未校验此重复适用限制。
	c:RegisterEffect(e1)
	-- ②：自己墓地有「急袭猛禽」怪兽存在的场合把墓地的这张卡除外才能发动。这个回合，自己受到的全部伤害变成0。（注：据官方 FAQ 21648584，若已适用“这个回合自己受到的全部伤害变成0”效果则不能再发动，脚本未校验该重复限制）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCondition(c21648584.damcon)
	-- 设置墓地效果的发动代价为aux.bfgcost：检查这张卡自身能否作为代价除外，并将墓地的这张卡以表侧表示除外。
	e2:SetCost(aux.bfgcost)
	e2:SetOperation(c21648584.damop)
	c:RegisterEffect(e2)
end
-- ①效果的结算函数：向发动玩家注册一个持续至回合结束的全场效果，使其怪兽区中的「急袭猛禽」怪兽不会被战斗破坏。
function c21648584.activate(e,tp,eg,ep,ev,re,r,rp)
	-- ①效果适用部分（“①：这个回合，自己场上的「急袭猛禽」怪兽不会被战斗破坏。”）及后续辅助与②效果函数片段：为自己场上「急袭猛禽」怪兽注册本回合战破抗性（覆盖适用后出场的怪兽），并紧接抗性筛选、墓地免伤发动条件与②效果伤害归0处理。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c21648584.indtg)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetValue(1)
	-- 向玩家tp注册持续至本回合结束的战斗破坏抗性全场效果。
	Duel.RegisterEffect(e1,tp)
end
-- 抗性适用范围过滤函数：仅对字段为「急袭猛禽」（0xba）的怪兽生效。
function c21648584.indtg(e,c)
	return c:IsSetCard(0xba)
end
-- 墓地条件筛选函数：判定卡片是否为字段「急袭猛禽」（0xba）的怪兽卡。
function c21648584.cfilter(c)
	return c:IsSetCard(0xba) and c:IsType(TYPE_MONSTER)
end
-- ②效果的发动条件：检查自己墓地是否存在至少1只「急袭猛禽」怪兽。
function c21648584.damcon(e,tp,eg,ep,ev,re,r,rp)
	-- 在自己墓地中检索是否存在满足cfilter条件的「急袭猛禽」怪兽。
	return Duel.IsExistingMatchingCard(c21648584.cfilter,tp,LOCATION_GRAVE,0,1,nil)
end
-- ②效果的结算函数：向玩家tp注册两个持续至本回合结束的效果，分别为将受到的全部伤害（战斗与效果）变为0（EFFECT_CHANGE_DAMAGE）以及标记不受效果伤害（EFFECT_NO_EFFECT_DAMAGE）。
function c21648584.damop(e,tp,eg,ep,ev,re,r,rp)
	-- ②：这个回合，自己受到的全部伤害变成0。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CHANGE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetValue(0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向玩家tp注册持续至本回合结束的伤害数值改写效果（EFFECT_CHANGE_DAMAGE，值固定为0）。
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_NO_EFFECT_DAMAGE)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 向玩家tp注册持续至本回合结束的“不受效果伤害”状态标记效果（EFFECT_NO_EFFECT_DAMAGE），用于相关效果判定。
	Duel.RegisterEffect(e2,tp)
end
