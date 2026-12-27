--超こいこい
-- 效果：
-- 「超来来」在1回合只能发动1张。
-- ①：从自己卡组上面把3张卡翻开，那之中的「花札卫」怪兽尽可能无视召唤条件特殊召唤。这个效果特殊召唤的怪兽的等级变成2星，效果无效化。剩下的卡全部里侧表示除外，自己失去除外的卡数量×1000基本分。
-- ②：把墓地的这张卡除外，把自己场上1只怪兽解放才能发动。从手卡把1只「花札卫」怪兽无视召唤条件特殊召唤。
function c66171432.initial_effect(c)
	-- 「超来来」在1回合只能发动1张。①：从自己卡组上面把3张卡翻开，那之中的「花札卫」怪兽尽可能无视召唤条件特殊召唤。剩下的卡全部里侧表示除外，自己失去除外的卡数量×1000基本分。【问题】e1的SetCategory漏写CATEGORY_REMOVE，且target未登记CATEGORY_REMOVE操作信息。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(66171432,0))  --"卡组特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,66171432+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c66171432.target)
	e1:SetOperation(c66171432.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，把自己场上1只怪兽解放才能发动。从手卡把1只「花札卫」怪兽无视召唤条件特殊召唤。【问题】sptg中GetLocationCount(tp,LOCATION_MZONE)>-1未排除额外怪兽区(EMZ)怪兽，满主怪兽区时解放EMZ怪兽会导致空发亏代价。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(66171432,1))  --"手卡特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCost(c66171432.spcost)
	e2:SetTarget(c66171432.sptg)
	e2:SetOperation(c66171432.spop)
	c:RegisterEffect(e2)
end
-- 定义「花札卫」怪兽过滤函数：筛选「花札卫」(0xe6)字段且能无视召唤条件被特殊召唤的卡
function c66171432.filter(c,e,tp)
	return c:IsSetCard(0xe6) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- 定义①效果的发动目标：检查玩家可除外、可特殊召唤、怪兽区有空位、未受烈焰侠相关限制（63060238，注：脚本旧惯用法）且卡组至少有3张卡
function c66171432.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家是否可以执行除外操作
	if chk==0 then return Duel.IsPlayerCanRemove(tp)
		-- 检查玩家是否可以执行特殊召唤操作
		and Duel.IsPlayerCanSpecialSummon(tp)
		-- 检查自己怪兽区是否存在至少1个可用空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查玩家是否未受到63060238相关限制效果影响
		and not Duel.IsPlayerAffectedByEffect(tp,63060238)
		-- 检查自己卡组剩余卡数是否大于2（至少3张）
		and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>2 end
end
-- 定义①效果的结算处理：翻开卡组顶3张，尽可能无视召唤条件特召其中的「花札卫」怪兽（等级变2且效果无效），其余里侧除外并按除外数×1000失去基本分
function c66171432.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若玩家当前无法执行除外操作，则直接结束处理
	if not Duel.IsPlayerCanRemove(tp) then return end
	-- 翻开自己卡组最上方的3张卡给双方确认
	Duel.ConfirmDecktop(tp,3)
	-- 获取自己卡组最上方的3张卡组成卡片组g
	local g=Duel.GetDecktopGroup(tp,3)
	local sg=g:Filter(c66171432.filter,nil,e,tp)
	-- 获取自己怪兽区当前可用空位数ft
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if ft>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	if g:GetCount()>0 then
		-- 关闭洗切卡组检测，避免后续对翻开的卡组顶卡片操作时误洗卡组
		Duel.DisableShuffleCheck()
		if sg:GetCount()>0 and ft>0 then
			if sg:GetCount()>ft then
				-- 提示玩家选择要特殊召唤的卡
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				sg=sg:Select(tp,ft,ft,nil)
			end
			g:Sub(sg)
			local tc=sg:GetFirst()
			while tc do
				-- 逐张无视召唤条件以表侧表示步骤特殊召唤所选的「花札卫」怪兽
				if Duel.SpecialSummonStep(tc,0,tp,tp,true,false,POS_FACEUP) then
					if tc:GetLevel()>0 then
						-- 这个效果特殊召唤的怪兽的等级变成2星，
						local e1=Effect.CreateEffect(c)
						e1:SetType(EFFECT_TYPE_SINGLE)
						e1:SetCode(EFFECT_CHANGE_LEVEL)
						e1:SetValue(2)
						e1:SetReset(RESET_EVENT+RESETS_STANDARD)
						tc:RegisterEffect(e1)
					end
					-- 效果无效化。
					local e2=Effect.CreateEffect(c)
					e2:SetType(EFFECT_TYPE_SINGLE)
					e2:SetCode(EFFECT_DISABLE)
					e2:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e2)
					-- 效果无效化（补充EFFECT_DISABLE_EFFECT使其发动后的效果也无效，并设RESET_TURN_SET）。
					local e3=Effect.CreateEffect(c)
					e3:SetType(EFFECT_TYPE_SINGLE)
					e3:SetCode(EFFECT_DISABLE_EFFECT)
					e3:SetValue(RESET_TURN_SET)
					e3:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc:RegisterEffect(e3)
				end
				tc=sg:GetNext()
			end
			-- 完成批量步骤特殊召唤并统一触发相关事件
			Duel.SpecialSummonComplete()
		end
		-- 将剩余未特殊召唤的卡里侧表示除外。【确认真实缺陷 / YGO402】e1的SetCategory只写了CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON，漏写了CATEGORY_REMOVE（且target中亦未SetOperationInfo登记CATEGORY_REMOVE）。影响：依赖CATEGORY_REMOVE分类检测的卡片或效果（如王家长眠之谷相关以外的除外分类判定）无法识别本卡包含除外效果；修正思路：在e1:SetCategory中补加CATEGORY_REMOVE。
		Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT)
		-- 获取上一次实际被除外的卡片组og
		local og=Duel.GetOperatedGroup()
		local ct=og:FilterCount(Card.IsLocation,nil,LOCATION_REMOVED)
		if ct>0 then
			-- 从自己当前基本分中扣除实际除外数量ct×1000点LP
			Duel.SetLP(tp,Duel.GetLP(tp)-ct*1000)
		end
	end
end
-- 定义②效果的发动代价：检查自身可从墓地作为代价除外且场上存在可解放怪兽
function c66171432.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost()
		-- 检查自己场上是否存在至少1只可解放的怪兽
		and Duel.CheckReleaseGroup(tp,nil,1,nil) end
	-- 将墓地的这张卡表侧表示除外作为代价
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
	-- 让玩家从自己场上选择1只怪兽用于解放
	local g=Duel.SelectReleaseGroup(tp,nil,1,1,nil)
	-- 以代价原因解放所选怪兽
	Duel.Release(g,REASON_COST)
end
-- 定义②效果的发动目标：检查空位与手卡「花札卫」怪兽并登记操作信息
function c66171432.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 【确认真实缺陷 / YGO355】使用Duel.GetLocationCount(tp,LOCATION_MZONE)>-1判断空位存在Bug。原因：spcost用CheckReleaseGroup/SelectReleaseGroup(tp,nil,1,1,nil)选择解放怪兽，可能选中额外怪兽区(EMZ)怪兽，而解放EMZ怪兽并不会腾出主要怪兽区空位；影响：当主怪兽区满5格且EMZ有怪时0>-1为true，玩家可强行发动e2并支付除外+解放代价，但结算时spop因GetLocationCount<=0直接return，导致空发白亏资源；修正思路：改用Duel.GetMZoneCount(tp,c)>0在解放过滤函数中校验腾出的主怪兽区空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 检查自己手卡是否存在至少1只满足filter条件的「花札卫」怪兽
		and Duel.IsExistingMatchingCard(c66171432.filter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记当前连锁将从手卡特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 定义②效果的结算处理：若怪兽区仍有空位，则从手卡选1只「花札卫」怪兽无视召唤条件特殊召唤
function c66171432.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区当前无可用空位则直接结束处理（满场误解放EMZ怪兽后将在此空发）
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己手卡选择1只满足filter条件的「花札卫」怪兽
	local g=Duel.SelectMatchingCard(tp,c66171432.filter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选怪兽以表侧表示无视召唤条件特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP)
	end
end
