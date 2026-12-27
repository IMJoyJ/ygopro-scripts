--Dボーイズ
-- 效果：
-- 反转：可以从卡组把「D少年组」任意数量表侧攻击表示特殊召唤。那之后，自己受到这个效果特殊召唤的怪兽数量×1000的数值的伤害。
function c79279397.initial_effect(c)
	-- 反转：可以从卡组把「D少年组」任意数量表侧攻击表示特殊召唤。那之后，自己受到这个效果特殊召唤的怪兽数量×1000的数值的伤害。 [缺陷/YGO402：e1的SetCategory仅写了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_DAMAGE（且target中未登记CATEGORY_DAMAGE的OperationInfo）；因特召后必然造成效果伤害，应改为CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE]
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(79279397,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetTarget(c79279397.target)
	e1:SetOperation(c79279397.spop)
	c:RegisterEffect(e1)
end
-- 效果的目标检查函数：确认自己怪兽区至少有1个空位且卡组存在可表侧攻击表示特殊召唤的「D少年组」。
function c79279397.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个可用空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查卡组中是否存在至少1只满足特殊召唤条件的「D少年组」。
		and Duel.IsExistingMatchingCard(c79279397.filter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记当前连锁的操作信息：预计从自己卡组特殊召唤至少1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 定义过滤函数：筛选卡号为79279397（「D少年组」）且可以被当前效果以表侧攻击表示特殊召唤的卡。
function c79279397.filter(c,e,tp)
	return c:IsCode(79279397) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK)
end
-- 效果的处理函数：按可用怪兽区数量（受青眼精灵龙限制时最多1只）从卡组特召任意数量「D少年组」，若成功特召则中断时点后给自己造成特召数量×1000的效果伤害。
function c79279397.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区当前可用的空格数量。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 向发动玩家发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己卡组选择1至ft张满足条件的「D少年组」。
	local g=Duel.SelectMatchingCard(tp,c79279397.filter,tp,LOCATION_DECK,0,1,ft,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「D少年组」以表侧攻击表示特殊召唤到自己场上，并记录实际特召成功的怪兽数量ct。
		local ct=Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_ATTACK)
		if ct>0 then
			-- 中断效果处理，使后续伤害处理视为与特殊召唤不同时发生（按「那之后」处理，会导致部分「时」型选发效果错时点）。
			Duel.BreakEffect()
			-- 以效果原因给发动者造成特召数量×1000的伤害。 [缺陷/YGO402：确认属真实脚本缺陷，所属效果e1的SetCategory(CATEGORY_SPECIAL_SUMMON)漏写了CATEGORY_DAMAGE。卡文规定特召后必然给予自己伤害，缺少CATEGORY_DAMAGE会导致依赖Effect:IsHasCategory判定伤害效果的相关卡片/机制无法识别e1包含伤害效果；正确思路是将e1的SetCategory改为CATEGORY_SPECIAL_SUMMON+CATEGORY_DAMAGE，并可在target中补充SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,0)]
			Duel.Damage(tp,ct*1000,REASON_EFFECT)
		end
	end
end
