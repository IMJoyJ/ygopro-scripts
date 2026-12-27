--魁炎星王－ソウコ
-- 效果：
-- 兽战士族4星怪兽×2
-- ①：这张卡超量召唤成功时才能发动。从卡组把1张「炎舞」魔法·陷阱卡盖放。
-- ②：1回合1次，把这张卡1个超量素材取除才能发动。兽战士族以外的场上的全部效果怪兽的效果直到对方回合结束时无效化。
-- ③：这张卡从场上送去墓地时，把自己场上3张表侧表示的「炎舞」魔法·陷阱卡送去墓地才能发动。4星以下而相同攻击力的2只兽战士族怪兽从卡组守备表示特殊召唤。
function c96381979.initial_effect(c)
	-- 定义超量召唤手续：使用2只4星兽战士族怪兽作为超量素材
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_BEASTWARRIOR),4,2)
	c:EnableReviveLimit()
	-- ①：这张卡超量召唤时才能发动。从卡组把1张「炎舞」魔法·陷阱卡在自己场上盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(96381979,0))  --"盖放"
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c96381979.setcon)
	e1:SetTarget(c96381979.settg)
	e1:SetOperation(c96381979.setop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，把这张卡1个超量素材取除才能发动。兽战士族以外的场上的全部效果怪兽的效果直到对方回合结束时无效化。（注意：e2的EFFECT_DISABLE_EFFECT缺少SetValue(RESET_TURN_SET)，详见第79行诊断注释）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(96381979,1))  --"效果无效"
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCost(c96381979.discost)
	e2:SetTarget(c96381979.distg)
	e2:SetOperation(c96381979.disop)
	c:RegisterEffect(e2)
	-- ③：这张卡从场上送去墓地时，把自己场上3张表侧表示的「炎舞」魔法·陷阱卡送去墓地才能发动。4星以下而相同攻击力的2只兽战士族怪兽从卡组守备表示特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(96381979,2))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(c96381979.spcon)
	e3:SetCost(c96381979.spcost)
	e3:SetTarget(c96381979.sptg)
	e3:SetOperation(c96381979.spop)
	c:RegisterEffect(e3)
end
-- ①效果发动条件：判断这张卡是否通过超量召唤方式特殊召唤登场
function c96381979.setcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
-- ①效果盖放过滤：卡名含有「炎舞」(0x7c)的魔法卡或陷阱卡，且能够盖放
function c96381979.filter(c)
	return c:IsSetCard(0x7c) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
-- ①效果发动时检查：确认自己卡组是否存在可盖放的「炎舞」魔陷
function c96381979.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在满足c96381979.filter的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c96381979.filter,tp,LOCATION_DECK,0,1,nil) end
end
-- ①效果处理：提示玩家从卡组选择1张「炎舞」魔法·陷阱卡在自己场上盖放
function c96381979.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送选择盖放卡片的提示信息（请选择要盖放的卡）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 从自己卡组选择1张满足c96381979.filter的卡
	local g=Duel.SelectMatchingCard(tp,c96381979.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡盖放在自己场上
		Duel.SSet(tp,g:GetFirst())
	end
end
-- ②效果发动代价：检查并取除这张卡的1个超量素材
function c96381979.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②效果对象过滤：表侧表示、非兽战士族的效果怪兽
function c96381979.dfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT) and not c:IsRace(RACE_BEASTWARRIOR)
end
-- ②效果发动时检查：确认双方怪兽区是否存在满足c96381979.dfilter的怪兽
function c96381979.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方怪兽区是否存在至少1只满足c96381979.dfilter的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c96381979.dfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
end
-- ②效果处理：遍历双方场上全部兽战士族以外的表侧表示效果怪兽，赋予持续到对方回合结束时(2个结束阶段)的效果无效化
function c96381979.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方怪兽区全部满足c96381979.dfilter的怪兽组g
	local g=Duel.GetMatchingGroup(c96381979.dfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	local tc=g:GetFirst()
	local c=e:GetHandler()
	while tc do
		-- 兽战士族以外的场上的全部效果怪兽的效果直到对方回合结束时无效化。（注册EFFECT_DISABLE使怪兽自身效果无效）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
		tc:RegisterEffect(e1)
		-- 兽战士族以外的场上的全部效果怪兽的效果直到对方回合结束时无效化。（注册EFFECT_DISABLE_EFFECT使发动的效果无效，但缺少SetValue(RESET_TURN_SET)，详见第79行诊断注释）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实缺陷 / YGO307】此处 EFFECT_DISABLE_EFFECT 缺少 e2:SetValue(RESET_TURN_SET)。经核查 ocgcore/processor.cpp 第2067与4115行，当受影响怪兽发动效果时，引擎创建的 EFFECT_DISABLE_CHAIN 子效果其 reset_flag 直接取 deffect->get_value()（而非 e2 的 reset_flag）。缺少 SetValue(RESET_TURN_SET) 时该值为0，导致怪兽连锁发动效果后若变为里侧表示，其已入连锁的 EFFECT_DISABLE_CHAIN 不会因 RESET_TURN_SET 而重置，仍会被错误地无效化。正确思路：补充 e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
end
-- ③效果发动条件：判断这张卡被送去墓地前的原位置是否在场上(LOCATION_ONFIELD)
function c96381979.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- ③效果代价过滤：自己场上表侧表示、卡名含有「炎舞」(0x7c)的魔法·陷阱卡且能够作为代价送去墓地
function c96381979.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x7c) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGraveAsCost()
end
-- ③效果发动代价检查：满足自己场上存在3张符合条件的「炎舞」魔陷，或受「炎星仙-鹫真人」(46241344)免代价效果影响时可发动
function c96381979.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在至少3张满足c96381979.cfilter的表侧表示「炎舞」魔陷
	if chk==0 then return Duel.IsExistingMatchingCard(c96381979.cfilter,tp,LOCATION_ONFIELD,0,3,nil)
		-- 检测【炎星仙-鹫真人】(46241344)的效果是否生效中。若在生效中，自己把「炎星」怪兽的效果发动的场合，也能不把自己的手卡·场上的「炎星」卡以及「炎舞」卡送去墓地来发动。
		or Duel.IsPlayerAffectedByEffect(tp,46241344) end
	-- 执行代价判定：若场上存在3张可用「炎舞」魔陷，且未受「炎星仙-鹫真人」影响或玩家选择不免代价发动，则需支付送墓代价
	if Duel.IsExistingMatchingCard(c96381979.cfilter,tp,LOCATION_ONFIELD,0,3,nil)
		-- 检测【炎星仙-鹫真人】(46241344)的效果是否生效中。若在生效中，自己把「炎星」怪兽的效果发动的场合，也能不把自己的手卡·场上的「炎星」卡以及「炎舞」卡送去墓地来发动。
		and (not Duel.IsPlayerAffectedByEffect(tp,46241344) or not Duel.SelectYesNo(tp,aux.Stringid(46241344,0))) then  --"是否不把卡送去墓地发动？"
		-- 向自己玩家发送选择送墓卡片的提示信息（请选择要送去墓地的卡）
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		-- 从自己场上选择3张满足c96381979.cfilter的卡
		local g=Duel.SelectMatchingCard(tp,c96381979.cfilter,tp,LOCATION_ONFIELD,0,3,3,nil)
		-- 将选中的3张卡作为代价送去墓地
		Duel.SendtoGrave(g,REASON_COST)
	end
end
-- ③效果特召过滤：4星以下、兽战士族且能以表侧守备表示被该效果特殊召唤的怪兽
function c96381979.spfilter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsRace(RACE_BEASTWARRIOR) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 判断怪兽c在卡组组g中是否存在另一只与其攻击力相同的怪兽
function c96381979.afilter1(c,g)
	return g:IsExists(c96381979.afilter2,1,c,c:GetAttack())
end
-- 判断怪兽c的攻击力是否等于给定值atk
function c96381979.afilter2(c,atk)
	return c:IsAttack(atk)
end
-- ③效果发动时检查：确认未受「青眼精灵龙」(59822133)禁止同时特召2只以上限制，自己怪兽区至少有2个空位，且卡组存在同攻击力的2只4星以下兽战士族怪兽，随后登记操作信息
function c96381979.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己卡组全部满足c96381979.spfilter的怪兽组g
		local g=Duel.GetMatchingGroup(c96381979.spfilter,tp,LOCATION_DECK,0,nil,e,tp)
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		return not Duel.IsPlayerAffectedByEffect(tp,59822133)
			-- 检查自己主要怪兽区空位大于1且g中存在同攻击力的一对怪兽
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>1 and g:IsExists(c96381979.afilter1,1,nil,g)
	end
	-- 登记操作信息：预计从自己卡组特殊召唤2只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_DECK)
end
-- ③效果处理：在未受「青眼精灵龙」限制且有2个以上空位时，从卡组选出同攻击力的2只4星以下兽战士族怪兽同时表侧守备表示特殊召唤
function c96381979.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 检查自己主要怪兽区空位是否小于2，不足则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 then return end
	-- 获取自己卡组全部满足c96381979.spfilter的怪兽组g
	local g=Duel.GetMatchingGroup(c96381979.spfilter,tp,LOCATION_DECK,0,nil,e,tp)
	local dg=g:Filter(c96381979.afilter1,nil,g)
	if dg:GetCount()>=1 then
		-- 向自己玩家发送选择第一只特殊召唤怪兽的提示信息（请选择要特殊召唤的卡）
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tc1=dg:Select(tp,1,1,nil):GetFirst()
		-- 向自己玩家发送选择第二只特殊召唤怪兽的提示信息（请选择要特殊召唤的卡）
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tc2=dg:FilterSelect(tp,c96381979.afilter2,1,1,tc1,tc1:GetAttack()):GetFirst()
		-- 以表侧守备表示将第一只怪兽tc1开始分步特殊召唤
		Duel.SpecialSummonStep(tc1,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		-- 以表侧守备表示将第二只怪兽tc2开始分步特殊召唤
		Duel.SpecialSummonStep(tc2,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		-- 完成两只怪兽的同时分步特殊召唤结算
		Duel.SpecialSummonComplete()
	end
end
