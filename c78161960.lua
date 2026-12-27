--リジェクト・リボーン
-- 效果：
-- ①：对方怪兽的直接攻击宣言时才能发动。战斗阶段结束。那之后，可以从自己墓地选调整和同调怪兽各1只特殊召唤。这个效果特殊召唤的怪兽的效果无效化。
function c78161960.initial_effect(c)
	-- ①：对方怪兽的直接攻击宣言时才能发动。战斗阶段结束。那之后，可以从自己墓地选调整和同调怪兽各1只特殊召唤。这个效果特殊召唤的怪兽的效果无效化。（注意：e1存在真实脚本缺陷，未设置SetTarget及CATEGORY_GRAVE_SPSUMMON，也未在SetOperationInfo中标注LOCATION_GRAVE，详见第41行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCondition(c78161960.condition)
	e1:SetCost(c78161960.cost)
	e1:SetOperation(c78161960.activate)
	c:RegisterEffect(e1)
end
-- 定义发动条件函数：对方怪兽直接攻击宣言时才满足条件
function c78161960.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断攻击怪兽的控制者为对方（1-tp）且不存在攻击对象（即直接攻击宣言）
	return eg:GetFirst():IsControler(1-tp) and Duel.GetAttackTarget()==nil
end
-- 定义发动代价函数：无实际代价，但为发动玩家注册持续到当前战斗阶段结束的标识效果（用于确保效果处理时仍处于本次发动所在的战斗阶段）
function c78161960.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 为自己（tp）注册编号78161960、在战斗阶段结束时重置的全局标识效果
	Duel.RegisterFlagEffect(tp,78161960,RESET_PHASE+PHASE_BATTLE,0,1)
end
-- 筛选器：判断卡片c是否为墓地里能被此效果特殊召唤的调整怪兽，且除c外墓地还存在满足filter2的同调怪兽
function c78161960.filter(c,e,tp)
	return c:IsType(TYPE_TUNER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 确认除这张调整怪兽c外，自己墓地里至少还有1只可被特殊召唤的同调怪兽
		and Duel.IsExistingMatchingCard(c78161960.filter2,tp,LOCATION_GRAVE,0,1,c,e,tp)
end
-- 筛选器：判断卡片c是否为能被此效果特殊召唤的同调怪兽
function c78161960.filter2(c,e,tp)
	return c:IsType(TYPE_SYNCHRO) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义效果处理函数：检查标识后强制结束对方战斗阶段；若自己怪兽区有至少2个空位且墓地同时存在可苏生的调整与同调怪兽，则可选择同时特殊召唤各1只并使其效果无效化
function c78161960.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 若未检测到本回合战斗阶段注册的78161960标识效果（例如已不在同一战斗阶段），则直接中止效果处理
	if Duel.GetFlagEffect(tp,78161960)==0 then return end
	local c=e:GetHandler()
	-- 强制跳过对方（1-tp）的当前战斗阶段（直到战斗步骤重置），即结束战斗阶段
	Duel.SkipPhase(1-tp,PHASE_BATTLE,RESET_PHASE+PHASE_BATTLE_STEP,1)
	-- 检查自己怪兽区域是否有至少2个可用空格（需同时特殊召唤2只怪兽）
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 检查自己墓地是否存在满足调整+同调各1只配对条件的可特殊召唤怪兽
		and Duel.IsExistingMatchingCard(c78161960.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		-- 询问玩家是否发动后续的墓地特殊召唤效果（弹窗提示“特殊召唤”）
		and Duel.SelectYesNo(tp,aux.Stringid(78161960,0)) then  --"特殊召唤"
		-- 插入效果中断点，使结束战斗阶段与随后的特殊召唤视为不同时处理（会影响时点判定）
		Duel.BreakEffect()
		-- 向自己发送选择提示：请选择要特殊召唤的卡（用于选择调整怪兽）
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己墓地选择1只符合条件（且受王家长眠之谷过滤）的调整怪兽加入卡片组g1
		local g1=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c78161960.filter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		-- 向自己发送选择提示：请选择要特殊召唤的卡（用于选择同调怪兽）
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己墓地选择1只除g1首卡外符合条件（且受王家长眠之谷过滤）的同调怪兽加入卡片组g2
		local g2=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c78161960.filter2),tp,LOCATION_GRAVE,0,1,1,g1:GetFirst(),e,tp)
		g1:Merge(g2)
		-- 将选出的调整与同调怪兽合并后一并表侧表示特殊召唤到自己场上。【真实脚本缺陷/YGO265】本卡e1为发动型效果且处理中包含非取对象从墓地特殊召唤怪兽，但e1未声明CATEGORY_GRAVE_SPSUMMON且未编写SetTarget/Duel.SetOperationInfo标注LOCATION_GRAVE；根据官方裁定（FAQ fid=23215），会导致《屋敷童》《闭锁世界的冥神》等检测墓地苏生信息的连锁效果无法正常对应发动，正确思路是在e1补充CATEGORY_GRAVE_SPSUMMON并增加SetTarget调用Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_GRAVE)
		Duel.SpecialSummon(g1,0,tp,tp,false,false,POS_FACEUP)
		local tc=g1:GetFirst()
		while tc do
			-- 这个效果特殊召唤的怪兽的效果无效化。（为每只特殊召唤的怪兽附加EFFECT_DISABLE，使其在场上时效果无效，标准事件重置）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			-- 这个效果特殊召唤的怪兽的效果无效化。（同时附加EFFECT_DISABLE_EFFECT，使其已发动的效果处理也无效，标准事件重置并在变为里侧时解除）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e2)
			tc=g1:GetNext()
		end
	end
end
