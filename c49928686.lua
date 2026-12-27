--スプライト・ピクシーズ
-- 效果：
-- 这个卡名的①的方法的特殊召唤1回合只能有1次，②的效果1回合只能使用1次。
-- ①：自己场上有2星或者2阶的怪兽存在的场合，这张卡可以从手卡特殊召唤。
-- ②：其他的自己的2星·2阶·连接2的怪兽和对方怪兽进行战斗的伤害计算时，把手卡·场上的这张卡送去墓地才能发动。那只自己怪兽的攻击力·守备力直到回合结束时上升那只对方怪兽的攻击力数值。
function c49928686.initial_effect(c)
	-- 这个卡名的①的方法的特殊召唤1回合只能有1次。①：自己场上有2星或者2阶的怪兽存在的场合，这张卡可以从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(49928686,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,49928686+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c49928686.spcon)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：其他的自己的2星·2阶·连接2的怪兽和对方怪兽进行战斗的伤害计算时，把手卡·场上的这张卡送去墓地才能发动。那只自己怪兽的攻击力·守备力直到回合结束时上升那只对方怪兽的攻击力数值。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(49928686,1))
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e2:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e2:SetCountLimit(1,49928687)
	e2:SetCondition(c49928686.atkcon)
	e2:SetCost(c49928686.atkcost)
	e2:SetOperation(c49928686.atkop)
	c:RegisterEffect(e2)
end
-- 过滤条件：判断怪兽是否为表侧表示且等级为2星或阶级为2阶
function c49928686.filter(c)
	return (c:IsLevel(2) or c:IsRank(2)) and c:IsFaceup()
end
-- 特殊召唤手续的成立条件检查函数（①效果）
function c49928686.spcon(e,c)
	if c==nil then return true end
	-- 检查自己主要怪兽区是否有至少1个空位
	return Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
		-- 检查自己场上是否存在表侧表示的2星或2阶怪兽
		and Duel.IsExistingMatchingCard(c49928686.filter,c:GetControler(),LOCATION_MZONE,0,1,nil)
end
-- ②效果发动条件：获取自己与对方的战斗怪兽，要求双方均存在且自己怪兽为2星·2阶·连接2并且不是这张卡自身。【提示/YGO399(Info)】未校验对方怪兽攻击力是否大于0；参考「欧尼斯特」类裁定，纯攻击力增益选发效果通常不能对攻击力为0的对方怪兽空发，建议核实并视裁定补充 d:GetAttack()>0 判定（官方FAQ未单独列出此条）
function c49928686.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前处于战斗中的自己怪兽a和对方怪兽d
	local a,d=Duel.GetBattleMonster(tp)
	return a and d and (a:IsLevel(2) or a:IsRank(2) or a:IsLink(2)) and a~=e:GetHandler()
end
-- ②效果发动代价：检查自身是否可作为cost送去墓地，并将自身送去墓地
function c49928686.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将手卡或场上的这张卡作为发动代价送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- ②效果处理函数：使参与战斗的自己怪兽直到回合结束时攻击力与守备力上升对方战斗怪兽的攻击力数值
function c49928686.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 在效果处理时重新获取自己与对方的战斗怪兽a和d
	local a,d=Duel.GetBattleMonster(tp)
	-- 【真实缺陷/YGO330】Duel.GetBattleMonster 返回的 a 或 d 在连锁处理中若战斗怪兽离场或易主会返回 nil；此处直接调用 a:IsRelateToBattle() / d:IsRelateToBattle() 而未先判空，会触发 Lua nil 索引崩溃。应改为 if not a or not d or not a:IsRelateToBattle() or not d:IsRelateToBattle() then return end
	if not a:IsRelateToBattle() or not d:IsRelateToBattle() then return end
	-- 那只自己怪兽的攻击力·守备力直到回合结束时上升那只对方怪兽的攻击力数值。（此处创建攻击力上升效果，随后克隆为守备力上升效果）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(d:GetAttack())
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	a:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	a:RegisterEffect(e2)
end
