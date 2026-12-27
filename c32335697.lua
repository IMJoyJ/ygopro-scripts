--ホーンテッド・アンデット
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：从自己或者对方的墓地选1只不死族怪兽除外，把持有和那个等级相同等级的2只「祟灵衍生物」（不死族·暗·攻/守0）在自己场上特殊召唤。
-- ②：这张卡在墓地存在的场合才能发动。选除外的1只自己的不死族怪兽回到卡组，这张卡在自己场上盖放。这个效果盖放的这张卡从场上离开的场合除外。
function c32335697.initial_effect(c)
	-- ①：从自己或者对方的墓地选1只不死族怪兽除外，把持有和那个等级相同等级的2只「祟灵衍生物」（不死族·暗·攻/守0）在自己场上特殊召唤。（真缺陷：第55行在for循环内反复调用Duel.SpecialSummon，破坏了同时特殊召唤2只衍生物的规则逻辑，应改用SpecialSummonStep+SpecialSummonComplete）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(32335697,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_TOKEN+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,32335697)
	e1:SetTarget(c32335697.target)
	e1:SetOperation(c32335697.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的场合才能发动。选除外的1只自己的不死族怪兽回到卡组，这张卡在自己场上盖放。这个效果盖放的这张卡从场上离开的场合除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(32335697,1))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1,32335697)
	e2:SetTarget(c32335697.settg)
	e2:SetOperation(c32335697.setop)
	c:RegisterEffect(e2)
end
-- 筛选墓地中等级1以上、不死族、可以除外，且玩家tp可以按其等级特殊召唤「祟灵衍生物」（32335698）的怪兽。
function c32335697.rmfilter(c,tp)
	return c:IsRace(RACE_ZOMBIE) and c:IsLevelAbove(1) and c:IsAbleToRemove()
		-- 检查玩家tp当前能否特殊召唤对应等级的「祟灵衍生物」（不死族·暗·攻/守0）。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,32335698,nil,TYPES_TOKEN_MONSTER,0,0,c:GetLevel(),RACE_ZOMBIE,ATTRIBUTE_DARK)
end
-- ①效果的target函数：检查自己怪兽区至少有2个空位、双方墓地有符合rmfilter的不死族怪兽，且未受「青眼精灵龙」（59822133）禁止同时特召2只以上的限制。
function c32335697.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动时自己怪兽区可用的空格数是否大于1（至少2个空位）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 检查自己或对方墓地是否存在至少1只满足rmfilter条件的怪兽。
		and Duel.IsExistingMatchingCard(c32335697.rmfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil,tp)
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and not Duel.IsPlayerAffectedByEffect(tp,59822133) end
	-- 向引擎声明本次连锁将从双方墓地除外1张卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,PLAYER_ALL,LOCATION_GRAVE)
	-- 向引擎声明本次连锁预计特殊召唤2只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,0,0)
	-- 向引擎声明本次连锁涉及特殊召唤2只衍生物的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,2,0,0)
end
-- ①效果的处理函数：再次检查空位与精灵龙限制后，选1只不死族怪兽除外并特殊召唤2只同等级的「祟灵衍生物」。
function c32335697.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=1 or Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 提示玩家tp选择墓地中要除外的不死族怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己或对方墓地选择1只满足rmfilter条件的怪兽作为tc。
	local tc=Duel.SelectMatchingCard(tp,c32335697.rmfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil,tp):GetFirst()
	-- 将选中的怪兽tc表侧除外，并确认操作成功且tc实际位于除外区。
	if tc and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_REMOVED)
		-- 再次确认玩家tp当前可以按tc的等级特殊召唤「祟灵衍生物」。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,32335698,nil,TYPES_TOKEN_MONSTER,0,0,tc:GetLevel(),RACE_ZOMBIE,ATTRIBUTE_DARK) then
		for i=1,2 do
			-- 创建1只「祟灵衍生物」（32335698）。
			local token=Duel.CreateToken(tp,32335698)
			-- 把持有和那个等级相同等级的2只「祟灵衍生物」（不死族·暗·攻/守0）在自己场上特殊召唤。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CHANGE_LEVEL)
			e1:SetValue(tc:GetLevel())
			token:RegisterEffect(e1)
			-- 【真缺陷/YGO377】在for循环体内直接反复调用Duel.SpecialSummon，未用Duel.BreakEffect()间隔，会把原本卡文规定的“同时特殊召唤2只”拆成两次独立的特殊召唤（导致增殖的G抽卡次数、激流葬等召唤反应时点异常，且与前文检测「青眼精灵龙」禁止同时特召2只以上的逻辑矛盾）；正确写法是循环内改用Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)，循环结束后统一调用一次Duel.SpecialSummonComplete()。
			Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- ②效果的筛选函数：筛选自己除外区中表侧表示、不死族且可以返回卡组的怪兽。
function c32335697.setfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_ZOMBIE) and c:IsAbleToDeck()
end
-- ②效果的target函数：检查墓地中的本卡可以盖放，且自己除外区有至少1只可回卡组的不死族怪兽。
function c32335697.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsSSetable()
		-- 检查自己除外区是否存在至少1张满足setfilter条件的卡。
		and Duel.IsExistingMatchingCard(c32335697.setfilter,tp,LOCATION_REMOVED,0,1,nil) end
	-- 向引擎声明本卡将离开墓地的操作信息（用于王家长眠之谷等效果判定）。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
-- ②效果的处理函数：选1只自己除外的不死族怪兽洗回卡组，成功时将本卡盖放到自己场上并附加离场除外的效果。
function c32335697.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 提示玩家tp选择要返回卡组的除外不死族怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己除外区选择1只满足setfilter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,c32335697.setfilter,tp,LOCATION_REMOVED,0,1,1,nil)
	if #g>0 then
		-- 为选中的除外怪兽显示被选中（广义对象）的动画提示。
		Duel.HintSelection(g)
		-- 将选中的怪兽洗回卡组，若成功且本卡仍与效果关联则将本卡盖放到自己场上。
		if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and c:IsRelateToEffect(e) and Duel.SSet(tp,c)~=0 then
			-- 这个效果盖放的这张卡从场上离开的场合除外。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
			e1:SetValue(LOCATION_REMOVED)
			c:RegisterEffect(e1)
		end
	end
end
