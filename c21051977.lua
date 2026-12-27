--コロボックリ
-- 效果：
-- 自己的主要阶段时才能发动。从手卡把1只「松果小矮人」送去墓地，这张卡从手卡特殊召唤。
function c21051977.initial_effect(c)
	-- 自己的主要阶段时才能发动。从手卡把1只「松果小矮人」送去墓地，这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(21051977,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetTarget(c21051977.sptg)
	e1:SetOperation(c21051977.spop)
	c:RegisterEffect(e1)
end
-- 效果e1的target函数：检查怪兽区空位、手卡是否存在「松果小矮人」(67445676)以及自身能否特殊召唤。
function c21051977.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动时自己主要怪兽区是否有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡中是否存在至少1张卡名为「松果小矮人」(67445676)的卡。
		and Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_HAND,0,1,nil,67445676)
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	-- 登记本次连锁将这张卡特殊召唤的操作信息（注：此处漏登记了CATEGORY_TOGRAVE的SetOperationInfo）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果e1的处理函数：从手卡选择1只「松果小矮人」以效果送去墓地，然后特殊召唤手卡的这张卡。
function c21051977.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家tp发送提示（"请选择要送去墓地的卡"）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让tp从自己手卡选择1张「松果小矮人」(67445676)。
	local g=Duel.SelectMatchingCard(tp,Card.IsCode,tp,LOCATION_HAND,0,1,1,nil,67445676)
	if g:GetCount()==0 then return end
	-- 【真实脚本缺陷·YGO402】以效果原因将选中的「松果小矮人」送去墓地。问题：e1在initial_effect中仅设置了SetCategory(CATEGORY_SPECIAL_SUMMON)，漏写了CATEGORY_TOGRAVE（同时sptg中也漏写了SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND)）。影响：该送墓属于效果而非代价，缺少CATEGORY_TOGRAVE会导致依赖IsHasCategory/操作信息的检测（如灰流丽类或相关抗性/AI判定）无法识别e1包含送墓效果。修复：将e1的SetCategory改为CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE，并在sptg补充SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND)。
	Duel.SendtoGrave(g,REASON_EFFECT)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧表示特殊召唤到自己场上。
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
