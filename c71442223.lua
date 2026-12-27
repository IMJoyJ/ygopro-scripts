--方界輪廻
-- 效果：
-- ①：对方怪兽的直接攻击宣言时，以那1只攻击怪兽为对象才能发动。对方把那些同名怪兽尽可能从自身的手卡·卡组·墓地攻击表示特殊召唤。作为对象的怪兽以及这个效果特殊召唤的怪兽的攻击力变成0，给那些怪兽各放置1个方界指示物。有方界指示物放置的怪兽不能攻击，效果无效化。并且，再从自己手卡把1只4星以下的「方界」怪兽无视召唤条件特殊召唤。
function c71442223.initial_effect(c)
	-- ①：对方怪兽的直接攻击宣言时，以那1只攻击怪兽为对象才能发动。对方把那些同名怪兽尽可能从自身的手卡·卡组·墓地攻击表示特殊召唤。作为对象的怪兽以及这个效果特殊召唤的怪兽的攻击力变成0，给那些怪兽各放置1个方界指示物。有方界指示物放置的怪兽不能攻击，效果无效化。那之后，自己从手卡把1只4星以下的「方界」怪兽无视召唤条件特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCondition(c71442223.condition)
	e1:SetTarget(c71442223.target)
	e1:SetOperation(c71442223.activate)
	c:RegisterEffect(e1)
end
c71442223.mentioned_counter={
	[0x1038]=true,
}
-- 发动条件：对方怪兽的直接攻击宣言时
function c71442223.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前攻击怪兽是否为对方控制，且没有攻击对象（即直接攻击）
	return Duel.GetAttacker():IsControler(1-tp) and Duel.GetAttackTarget()==nil
end
-- 己方手卡特殊召唤筛选函数：4星以下的「方界」怪兽且能无视召唤条件被特殊召唤
function c71442223.spfilter1(c,e,tp)
	return c:IsSetCard(0xe3) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- 发动检查与取对象：检查攻击怪兽在场且可成为对象、自己手卡有4星以下「方界」怪兽且可放置指示物
function c71442223.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取此次战斗发起攻击的怪兽
	local at=Duel.GetAttacker()
	if chkc then return chkc==at end
	if chk==0 then return at:IsOnField() and at:IsCanBeEffectTarget(e)
		-- 检查自己手卡是否存在至少1只满足spfilter1条件的4星以下「方界」怪兽
		and Duel.IsExistingMatchingCard(c71442223.spfilter1,tp,LOCATION_HAND,0,1,nil,e,tp)
		-- 检查当前玩家是否可以向怪兽放置指示物
		and Duel.IsCanAddCounter(tp) end
	-- 将对方直接攻击的怪兽设置为当前连锁的对象卡
	Duel.SetTargetCard(at)
	-- 设置当前连锁从自己手卡特殊召唤1只怪兽的操作信息（注：未标注从对方卡组/墓地特殊召唤的操作信息）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 对方同名怪兽筛选函数：与对象怪兽卡号相同且可被表侧攻击表示特殊召唤
function c71442223.spfilter2(c,e,tp,tc)
	return c:IsCode(tc:GetCode()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK)
end
-- 效果处理：对方将手卡·卡组·墓地同名怪兽尽可能攻击表示特召，攻击力变0并各放1个方界指示物（不能攻击、效果无效），随后自己从手卡无视召唤条件特召1只4星以下「方界」怪兽
function c71442223.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁指定的攻击怪兽对象
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		local tg=Group.FromCards(tc)
		-- 获取对方当前可用的主要怪兽区空位数量
		local ft=Duel.GetLocationCount(1-tp,LOCATION_MZONE)
		-- 获取对方手卡·卡组·墓地中所有不受王家长眠之谷影响的同名怪兽组
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c71442223.spfilter2),1-tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,nil,e,1-tp,tc)
		if ft>0 and g:GetCount()>0 then
			-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
			if Duel.IsPlayerAffectedByEffect(1-tp,59822133) then ft=1 end
			local sg=g:Clone()
			if g:GetCount()>ft then
				-- 向对方发送选择提示：请选择要特殊召唤的卡
				Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				sg=g:Select(1-tp,ft,ft,nil)
				g:Remove(Card.IsLocation,nil,LOCATION_MZONE+LOCATION_GRAVE)
				-- [脚本缺陷/YGO266,YGO402] 1) 效果处理从卡组特召并调用了 Duel.SendtoGrave(g,REASON_EFFECT)，但 e1:SetCategory 未包含 CATEGORY_DECKDES 与 CATEGORY_TOGRAVE，且 SetOperationInfo 未标注 LOCATION_DECK，会导致《灰流丽》等无法连锁；2) 严重逻辑 bug：第 49-51 行在 sg=g:Select(...) 后未调用 g:Sub(sg) 排除已选入 sg 准备特召的怪兽，导致打算特殊召唤的怪兽也被误送进墓地。
				Duel.SendtoGrave(g,REASON_EFFECT)
			end
			local sc=sg:GetFirst()
			while sc do
				-- [脚本缺陷/YGO265] 此处包含非取对象从对方墓地（LOCATION_GRAVE）特殊召唤怪兽，但 e1:SetCategory 未声明 CATEGORY_GRAVE_SPSUMMON，且 SetOperationInfo 未标注 LOCATION_GRAVE。实际影响：会导致《屋敷童》《闭锁世界的冥神》无法连锁（参见官方 FAQ fid=23215）。正确思路：在 SetCategory 中补充 CATEGORY_GRAVE_SPSUMMON 并在 SetOperationInfo 标注墓地。
				Duel.SpecialSummonStep(sc,0,1-tp,1-tp,false,false,POS_FACEUP_ATTACK)
				sc=sg:GetNext()
			end
			-- 完成上述分步特殊召唤
			Duel.SpecialSummonComplete()
			-- 获取刚刚实际特殊召唤成功的怪兽组
			local og=Duel.GetOperatedGroup()
			tg:Merge(og)
		end
		local tc=tg:GetFirst()
		while tc do
			c71442223.counter(tc,c)
			tc=tg:GetNext()
		end
		-- 中断当前效果处理（使放置方界指示物与己方从手卡特殊召唤视为不同时发生）
		Duel.BreakEffect()
		-- 向自己发送选择提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己手卡选择1只满足spfilter1条件的4星以下「方界」怪兽
		local g2=Duel.SelectMatchingCard(tp,c71442223.spfilter1,tp,LOCATION_HAND,0,1,1,nil,e,tp)
		if g2:GetCount()>0 then
			-- 将选中的「方界」怪兽无视召唤条件表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g2,0,tp,tp,true,false,POS_FACEUP)
		end
	end
end
-- 方界指示物附带的持续条件函数：检查怪兽是否放置有方界指示物（0x1038）
function c71442223.disable(e)
	return e:GetHandler():GetCounter(0x1038)>0
end
-- 辅助函数：将怪兽攻击力变为0、放置1个方界指示物，并赋予持有方界指示物时不能攻击且效果无效化的永续效果
function c71442223.counter(tc,ec)
	-- 作为对象的怪兽以及这个效果特殊召唤的怪兽的攻击力变成0，给那些怪兽各放置1个方界指示物。
	local e1=Effect.CreateEffect(ec)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SET_ATTACK_FINAL)
	e1:SetValue(0)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e1)
	tc:AddCounter(0x1038,1)
	-- 有方界指示物放置的怪兽不能攻击，效果无效化。
	local e2=Effect.CreateEffect(ec)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_CANNOT_ATTACK)
	e2:SetCondition(c71442223.disable)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_DISABLE)
	tc:RegisterEffect(e3)
end
