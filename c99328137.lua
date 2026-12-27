--氷騎士
-- 效果：
-- ①：这张卡的攻击力上升自己场上的水族怪兽数量×400。
-- ②：1回合1次，自己主要阶段才能发动。这个回合，自己在通常召唤外加上只有1次，自己主要阶段可以把1只水属性怪兽召唤。这个效果的发动后，直到回合结束时自己不是水属性怪兽不能召唤·特殊召唤。
function c99328137.initial_effect(c)
	-- ①：这张卡的攻击力上升自己场上的水族怪兽数量×400。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(c99328137.val)
	c:RegisterEffect(e1)
	-- ②：1回合1次，自己主要阶段才能发动。这个回合，自己在通常召唤外加上只有1次，自己主要阶段可以把1只水属性怪兽召唤。这个效果的发动后，直到回合结束时自己不是水属性怪兽不能召唤·特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(99328137,0))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c99328137.sumtg)
	e2:SetOperation(c99328137.sumop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选表侧表示且种族为水族（RACE_AQUA）的怪兽。
function c99328137.cfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_AQUA)
end
-- 攻击力加成数值计算函数：统计控制者场上表侧表示的水族怪兽数量并乘以400。
function c99328137.val(e,c)
	-- 返回控制者主要怪兽区表侧表示水族怪兽的数量×400，作为攻击力上升值。
	return Duel.GetMatchingGroupCount(c99328137.cfilter,c:GetControler(),LOCATION_MZONE,0,nil)*400
end
-- 效果②的target函数：检查玩家当前能否进行通常召唤、是否尚可使用追加召唤权，以及本回合是否未受本卡ID（99328137）标识效果影响。
function c99328137.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家tp当前能否进行通常召唤且是否具备通常召唤外的追加召唤资格。
	if chk==0 then return Duel.IsPlayerCanSummon(tp) and Duel.IsPlayerCanAdditionalSummon(tp)
		-- 检查玩家tp本回合是否尚未注册标识效果99328137（避免重复叠加追加召唤权）。
		and Duel.GetFlagEffect(tp,99328137)==0 end
end
-- 效果②的处理函数：在尚未获得同类追加召唤标识时赋予本回合追加召唤1只水属性怪兽的权利，并施加直到回合结束时只能召唤·特殊召唤水属性怪兽的自肃。
function c99328137.sumop(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷/YGO362】复制粘贴漏改卡号：此处误查询了未在本脚本注册的无关他卡FlagEffect ID 94076521（本卡ID为99328137，且sumtg第30行与sumop第42行均使用99328137）。影响：无法正确拦截本卡已注册的99328137标识，反而会被他卡94076521错误拦截导致无法赋予追加召唤权。应改为if Duel.GetFlagEffect(tp,99328137)==0 then。
	if Duel.GetFlagEffect(tp,94076521)==0 then
		-- 这个回合，自己在通常召唤外加上只有1次，自己主要阶段可以把1只水属性怪兽召唤。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(99328137,1))  --"使用「冰骑士」的效果召唤"
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetTargetRange(LOCATION_HAND+LOCATION_MZONE,0)
		e1:SetCode(EFFECT_EXTRA_SUMMON_COUNT)
		e1:SetTarget(c99328137.extrasumtg)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 将赋予追加召唤次数的场地效果e1注册给玩家tp。
		Duel.RegisterEffect(e1,tp)
		-- 为玩家tp注册本卡ID（99328137）的标识效果，持续至回合结束时重置，用于标记本回合已获得该追加召唤权。
		Duel.RegisterFlagEffect(tp,99328137,RESET_PHASE+PHASE_END,0,1)
	end
	-- 这个效果的发动后，直到回合结束时自己不是水属性怪兽不能召唤·特殊召唤。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	e2:SetTarget(c99328137.splimit)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 将禁止召唤非水属性怪兽的效果e2注册给玩家tp。
	Duel.RegisterEffect(e2,tp)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	-- 将克隆自e2并改为禁止特殊召唤的效果e3注册给玩家tp。
	Duel.RegisterEffect(e3,tp)
end
-- 追加召唤目标过滤函数：仅允许水属性（ATTRIBUTE_WATER）怪兽使用此次追加召唤机会。
function c99328137.extrasumtg(e,c)
	return c:IsAttribute(ATTRIBUTE_WATER)
end
-- 召唤·特殊召唤限制过滤函数：返回非水属性怪兽，使其在回合结束前无法被玩家召唤·特殊召唤。
function c99328137.splimit(e,c)
	return not c:IsAttribute(ATTRIBUTE_WATER)
end
