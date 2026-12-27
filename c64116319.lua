--トゥーン・ハーピィ・レディ
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：自己场上有「卡通世界」存在的场合才能发动。这张卡从手卡特殊召唤。自己场上有其他的卡通怪兽存在的场合，可以再选对方场上1张魔法·陷阱卡破坏。
-- ②：这张卡在召唤·反转召唤·特殊召唤的回合不能攻击。
-- ③：自己场上有「卡通世界」存在，对方场上没有卡通怪兽存在的场合，这张卡可以直接攻击。
function c64116319.initial_effect(c)
	-- 记录此卡卡文记载了「卡通世界」(15259703)的卡名信息
	aux.AddCodeList(c,15259703)
	-- 这个卡名的①的效果1回合只能使用1次。①：自己场上有「卡通世界」存在的场合才能发动。这张卡从手卡特殊召唤。自己场上有其他的卡通怪兽存在的场合，可以再选对方场上1张魔法·陷阱卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(64116319,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,64116319)
	e1:SetCondition(c64116319.spcon1)
	e1:SetTarget(c64116319.sptg1)
	e1:SetOperation(c64116319.spop1)
	c:RegisterEffect(e1)
	-- ②：这张卡在召唤·反转召唤·特殊召唤的回合不能攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetOperation(c64116319.atklimit)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e3)
	local e4=e2:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
	-- ③：自己场上有「卡通世界」存在，对方场上没有卡通怪兽存在的场合，这张卡可以直接攻击。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_DIRECT_ATTACK)
	e5:SetCondition(c64116319.dircon)
	c:RegisterEffect(e5)
end
-- 在召唤·反转召唤·特殊召唤成功时，给这张卡附加直到回合结束时不能攻击的单体永续效果
function c64116319.atklimit(e,tp,eg,ep,ev,re,r,rp)
	-- ②：这张卡在召唤·反转召唤·特殊召唤的回合不能攻击。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e:GetHandler():RegisterEffect(e1)
end
-- 过滤函数：判断卡片是否为表侧表示的「卡通世界」(15259703)
function c64116319.cfilter1(c)
	return c:IsFaceup() and c:IsCode(15259703)
end
-- 过滤函数：判断卡片是否为表侧表示的卡通怪兽
function c64116319.cfilter2(c)
	return c:IsFaceup() and c:IsType(TYPE_TOON)
end
-- ③效果的适用条件：自己场上有表侧表示「卡通世界」且对方怪兽区没有表侧表示卡通怪兽
function c64116319.dircon(e)
	local tp=e:GetHandlerPlayer()
	-- 检查自己场上是否存在表侧表示的「卡通世界」
	return Duel.IsExistingMatchingCard(c64116319.cfilter1,tp,LOCATION_ONFIELD,0,1,nil)
		-- 检查对方怪兽区是否不存在表侧表示的卡通怪兽
		and not Duel.IsExistingMatchingCard(c64116319.cfilter2,tp,0,LOCATION_MZONE,1,nil)
end
-- ①效果的发动条件：自己场上有表侧表示的「卡通世界」存在
function c64116319.spcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上是否存在表侧表示的「卡通世界」
	return Duel.IsExistingMatchingCard(c64116319.cfilter1,tp,LOCATION_ONFIELD,0,1,nil)
end
-- ①效果的发动检查与操作信息设置：确认自己怪兽区有空位且这张卡可以从手卡特殊召唤
function c64116319.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置当前连锁操作信息：预计特殊召唤这张卡本身（数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的效果处理：将自身从手卡特殊召唤，成功后若自己场上有其他卡通怪兽且对方场上有魔法·陷阱卡，可另行选择破坏其中1张
function c64116319.spop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 确认这张卡仍与当前效果关联，并将其从手卡表侧表示特殊召唤到自己怪兽区
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取对方场上全部魔法·陷阱卡组成的卡片组
		local g=Duel.GetMatchingGroup(Card.IsType,tp,0,LOCATION_ONFIELD,nil,TYPE_SPELL+TYPE_TRAP)
		-- 检查对方场上存在魔法·陷阱卡，且自己场上存在这张卡以外的表侧表示卡通怪兽
		if #g>0 and Duel.IsExistingMatchingCard(c64116319.cfilter2,tp,LOCATION_ONFIELD,0,1,c)
			-- 询问操作玩家是否要选对方场上1张魔法·陷阱卡破坏
			and Duel.SelectYesNo(tp,aux.Stringid(64116319,1)) then  --"是否选对方场上1张魔法·陷阱卡破坏？"
			-- 中断当前效果处理，使之后的破坏魔法·陷阱卡与之前的特殊召唤视为不同时处理
			Duel.BreakEffect()
			-- 向操作玩家发送选择提示：请选择要破坏的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 向双方显示被选中破坏的魔法·陷阱卡的对象提示动画（不取对象效果的视觉提示）
			Duel.HintSelection(sg)
			-- 将选中的对方魔法·陷阱卡以效果破坏。脚本缺陷(YGO402)：e1的SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_DESTROY（应改为CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY），会影响依赖HasCategory(CATEGORY_DESTROY)的效果判定与AI判断
			Duel.Destroy(sg,REASON_EFFECT)
		end
	end
end
