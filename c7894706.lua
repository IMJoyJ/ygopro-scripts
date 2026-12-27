--混沌の三幻魔
-- 效果：
-- 不能通常召唤的10星怪兽×3
-- 「混沌之三幻魔」1回合1次用融合召唤以及以下方法才能特殊召唤。
-- ●把自己场上的上记的卡送去墓地的场合可以从额外卡组特殊召唤。
-- ①：场上的这张卡1回合最多2次不会被效果破坏。
-- ②：自己·对方回合最多3次，以对方场上1只表侧表示怪兽为对象才能发动（同一连锁上最多1次）。那只怪兽的效果直到回合结束时无效。那之后，可以让自己基本分回复那个攻击力一半的数值。
local s,id,o=GetID()
-- 卡片初始化函数：注册融合召唤与接触融合手续、特殊召唤次数限制标识、特殊召唤条件、效果破坏抗性以及无效并回复LP的诱发即时效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 注册常规融合召唤手续：需要3只满足ffilter（不能通常召唤的10星怪兽）的怪兽作为融合素材。
	aux.AddFusionProcFunRep(c,s.ffilter,3,true)
	-- 注册接触融合手续：将自己怪兽区3只满足素材条件的怪兽作为特殊召唤素材送去墓地，从额外卡组特殊召唤。
	aux.AddContactFusionProcedure(c,s.fsmfiler(c),LOCATION_MZONE,0,Duel.SendtoGrave,REASON_SPSUMMON)
	-- 对应效果原文：「混沌之三幻魔」1回合1次用融合召唤以及以下方法才能特殊召唤。此辅助效果在以上述方法特殊召唤成功时记录本回合已特殊召唤的标识。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EVENT_SPSUMMON_SUCCESS)
	e0:SetCondition(s.condition)
	e0:SetOperation(s.regop)
	c:RegisterEffect(e0)
	-- 对应效果原文：「混沌之三幻魔」1回合1次用融合召唤以及以下方法才能特殊召唤。限制只能通过融合召唤且本回合尚未以此卡名特殊召唤过的方式特召。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(s.splimit)
	c:RegisterEffect(e1)
	-- 对应效果原文：①：场上的这张卡1回合最多2次不会被效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
	e2:SetCountLimit(2)
	e2:SetValue(s.valcon)
	c:RegisterEffect(e2)
	-- 对应效果原文：②：自己·对方回合最多3次，以对方场上1只表侧表示怪兽为对象才能发动（同一连锁上最多1次）。那只怪兽的效果直到回合结束时无效。那之后，可以让自己基本分回复那个攻击力一半的数值。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))  --"效果无效"
	e3:SetCategory(CATEGORY_DISABLE+CATEGORY_RECOVER)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(3)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
end
-- 接触融合素材过滤器工厂函数：返回一个过滤函数，确保素材可作为代价送墓且控制者本回合尚未特殊召唤过「混沌之三幻魔」。
function s.fsmfiler(ec)
	return	function(c)
				-- 检查该怪兽能否作为代价送去墓地，且控制者本回合没有本卡特殊召唤的Flag。
				return c:IsAbleToGraveAsCost() and Duel.GetFlagEffect(ec:GetControler(),id)==0
			end
end
-- 融合素材过滤条件：不能通常召唤（IsSummonableCard为false）且等级为10星的怪兽。
function s.ffilter(c)
	return not c:IsSummonableCard() and c:IsLevel(10)
end
-- 特殊召唤条件检查函数（splimit）：仅允许以融合召唤方式且玩家sp本回合尚未特殊召唤过本卡名时特殊召唤。
function s.splimit(e,se,sp,st)
	-- 判定召唤类型包含SUMMON_TYPE_FUSION且玩家sp的本卡名Flag计数为0。
	return bit.band(st,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION and Duel.GetFlagEffect(sp,id)==0
end
-- 标识记录触发条件：本卡是以融合召唤方式特殊召唤，或由自身接触融合手续特殊召唤。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_FUSION) or re:GetHandler()==c
end
-- 记录操作：给玩家tp注册持续到回合结束时的本卡名Flag效果，用于限制1回合1次特殊召唤。
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	-- 给玩家tp注册全局标识效果id，在回合结束阶段重置。
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
end
-- 效果破坏抗性的判定值：当破坏原因r包含REASON_EFFECT时返回true，抵消本次效果破坏（1回合最多2次）。
function s.valcon(e,re,r,rp)
	return bit.band(r,REASON_EFFECT)~=0
end
-- ②效果的target函数：检查同一连锁限制与对方场上是否存在可被无效的表侧表示效果怪兽，并取对象。
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- 若为已有对象复用检查，要求chkc位于对方怪兽区且满足NegateMonsterFilter。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and aux.NegateMonsterFilter(chkc) end
	-- 检查对方怪兽区是否存在至少1只表侧表示且未被无效的效果怪兽。
	if chk==0 then return Duel.IsExistingTarget(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,nil)
		and c:GetFlagEffect(id+o)==0
	end
	c:RegisterFlagEffect(id+o,RESET_EVENT+RESETS_STANDARD+RESET_CHAIN,0,1)
	-- 向发动玩家提示选择要无效的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让发动玩家从对方怪兽区选择1只满足NegateMonsterFilter的怪兽作为对象。
	local g=Duel.SelectTarget(tp,aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预计无效对象组g中的1只怪兽的效果。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- ②效果的处理函数（disop）：若对象仍表侧表示、与当前连锁有联系且可被无效，则无效其相关连锁并施加效果无效至回合结束，之后可选择回复其攻击力一半（向上取整）的LP。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToChain() and tc:IsCanBeDisabledByEffect(e) then
		-- 使与tc相关的已发动连锁无效，若tc变为里侧表示（RESET_TURN_SET）或连锁结束则重置。
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 对应效果原文：那只怪兽的效果直到回合结束时无效。（施加EFFECT_DISABLE禁用怪兽效果，离场或回合结束时重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 对应效果原文：那只怪兽的效果直到回合结束时无效。（施加EFFECT_DISABLE_EFFECT无效已发动或后续效果，但缺少SetValue(RESET_TURN_SET)）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实缺陷/YGO307】e2(EFFECT_DISABLE_EFFECT)缺少e2:SetValue(RESET_TURN_SET)。依据ocgcore/processor.cpp第2067/4115行，引擎派生EFFECT_DISABLE_CHAIN时读取deffect->get_value()作为额外重置标志；缺失会导致该怪兽变为里侧表示时无法正确重置无效状态，应补上e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		-- 手动立即刷新场上因本次效果导致的无效状态变化。
		Duel.AdjustInstantly()
		-- 若对象当前攻击力不为0，询问发动玩家是否回复基本分。
		if not tc:IsAttack(0) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否回复基本分？"
			-- 中断当前效果，使之后的回复LP视为与无效效果不同时处理。
			Duel.BreakEffect()
			-- 让发动玩家回复等于对象攻击力一半（math.ceil向上取整）的基本分。
			Duel.Recover(tp,math.ceil(tc:GetAttack()/2),REASON_EFFECT)
		end
	end
end
