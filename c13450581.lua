--デューカー・ツイン・ソード
local s,id,o=GetID()
-- 初始化卡片效果函数：注册手卡特殊召唤效果、场上投3次骰子提升攻击力并特召手卡怪兽的效果，以及对怪兽可进行2次攻击的永续效果。
function s.initial_effect(c)
	-- ①：自己场上有持有投掷骰子效果的表侧表示卡存在的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，自己主要阶段才能发动。投3次骰子，这张卡的攻击力直到回合结束时上升出目合计×350。2个以上出现相同出目的场合，可以再从手卡把1只怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DICE+CATEGORY_ATKCHANGE+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
	-- ③：这张卡在同1次的战斗阶段中可以向怪兽作2次攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
	e3:SetValue(1)
	c:RegisterEffect(e3)
end
-- 过滤函数：判断卡是否为表侧表示且拥有骰子标识属性（EFFECT_FLAG_DICE）的效果的卡。
function s.fieldfilter(c)
	-- 判断卡是否为表侧表示，且具有带有EFFECT_FLAG_DICE属性的效果。
	return c:IsFaceup() and c:IsEffectProperty(aux.EffectPropertyFilter(EFFECT_FLAG_DICE))
end
-- ①效果发动条件：检查自己场上是否存在持有投掷骰子效果的表侧表示卡。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上是否存在至少1张满足s.fieldfilter条件的卡。
	return Duel.IsExistingMatchingCard(s.fieldfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
-- ①效果目标设定：检查自己怪兽区是否有空位且自身可被特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置本次连锁的特殊召唤操作信息（将自身特殊召唤）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果处理函数：确认自身仍与连锁相关后，从手卡表侧表示特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将自身在自己场上表侧表示特殊召唤。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果目标设定：无条件通过检查并声明本次连锁包含投掷3次骰子的操作信息。
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置本次连锁的骰子操作信息（玩家tp投掷3次骰子）。
	Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,3)
end
-- 过滤函数：判断怪兽是否可以被特殊召唤。
function s.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果处理函数：投3次骰子并使自身攻击力上升出目合计×350至回合结束；若未受攻击力反转影响且至少2个出目相同，可选从手卡特召1只怪兽。
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 让玩家tp投掷3次骰子，并分别记录结果d1、d2、d3。
	local d1,d2,d3=Duel.TossDice(tp,3)
	local atk=(d1+d2+d3)*350
	if c:IsRelateToChain() and c:IsFaceup() and c:IsType(TYPE_MONSTER) then
		-- 使这张卡的攻击力直到回合结束时上升投掷骰子出目合计×350。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		local res=d1==d2 or d1==d3 or d2==d3
		-- 判断自身未受攻击力增减反转效果影响、有至少2个骰子出目相同且自己怪兽区有空位。
		if not c:IsHasEffect(EFFECT_REVERSE_UPDATE) and res and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 检查自己手卡是否存在满足s.spfilter条件的可特殊召唤怪兽。
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
			-- 询问玩家是否从手卡特殊召唤1只怪兽。
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			-- 插入效果中断，使手卡特殊召唤视为与攻击力上升不同时处理。
			Duel.BreakEffect()
			-- 向玩家发送选择要特殊召唤的卡的提示。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			-- 从自己手卡选择1只可特殊召唤的怪兽。
			local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
			-- 将所选怪兽在自己场上表侧表示特殊召唤。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
