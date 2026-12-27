--魔轟神獣チャワ
-- 效果：
-- ①：这张卡在手卡存在的场合才能发动。从手卡选1只「魔轰神」怪兽丢弃，这张卡特殊召唤。
function c29905795.initial_effect(c)
	-- ①：这张卡在手卡存在的场合才能发动。从手卡选1只「魔轰神」怪兽丢弃，这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(29905795,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetTarget(c29905795.tg)
	e1:SetOperation(c29905795.op)
	c:RegisterEffect(e1)
end
-- 定义丢弃过滤函数：筛选「魔轰神」怪兽。
function c29905795.filter(c)
	return c:IsSetCard(0x35) and c:IsType(TYPE_MONSTER)
end
-- 定义①效果的目标函数：检查自己怪兽区有空位、手卡有其他「魔轰神」怪兽且自身可以特殊召唤。
function c29905795.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己场上至少有1个可用的怪兽区。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 且自己手卡中除这张卡自身外存在至少1只「魔轰神」怪兽（防止无法先丢弃其他卡导致不能特召）。
		and Duel.IsExistingMatchingCard(c29905795.filter,tp,LOCATION_HAND,0,1,e:GetHandler())
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
	end
	-- 设置特殊召唤（CATEGORY_SPECIAL_SUMMON）的操作信息，预计特召这张卡自身。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理函数：从手卡选1只「魔轰神」怪兽丢弃，成功丢弃且自身仍与效果有联系时特殊召唤自身。
function c29905795.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取仍与当前效果保持联系的这张卡自身（若已离手则为nil），用于处理时优先避免误丢自身。
	local ec=aux.ExceptThisCard(e)
	-- 获取自己手卡中除这张卡自身外的「魔轰神」怪兽卡片组。
	local g=Duel.GetMatchingGroup(c29905795.filter,tp,LOCATION_HAND,0,ec)
	if #g==0 and ec then
		g:AddCard(ec)
	end
	-- 向发动方提示“请选择要丢弃的手牌”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
	local tc=g:Select(tp,1,1,nil):GetFirst()
	-- [确认脚本规范缺陷 / YGO402] 本卡①效果在效果处理时以 REASON_EFFECT+REASON_DISCARD 丢弃1只「魔轰神」怪兽并送去墓地，但 e1:SetCategory 仅声明了 CATEGORY_SPECIAL_SUMMON，未包含 CATEGORY_HANDES（或用于检测送墓的 CATEGORY_TOGRAVE），可能导致依赖 HasCategory 识别丢手/送墓效果的卡片无法正确判定；建议视规则/引擎惯例补上对应分类（至少补充 CATEGORY_HANDES，必要时同步评估 CATEGORY_TOGRAVE）。
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT+REASON_DISCARD)>0 and c:IsRelateToEffect(e) then
		-- 将这张卡自身表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
