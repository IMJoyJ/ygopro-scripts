--黒魔族復活の棺
-- 效果：
-- ①：对方对怪兽的召唤·特殊召唤成功时，以那1只怪兽和自己场上1只魔法师族怪兽为对象才能发动。那2只怪兽送去墓地。那之后，可以从自己的卡组·墓地选1只魔法师族·暗属性怪兽特殊召唤。
function c9287078.initial_effect(c)
	-- ①：对方对怪兽的召唤·特殊召唤成功时，以那1只怪兽和自己场上1只魔法师族怪兽为对象才能发动。那2只怪兽送去墓地。那之后，可以从自己的卡组·墓地选1只魔法师族·暗属性怪兽特殊召唤。（注：e1未声明CATEGORY_GRAVE_SPSUMMON且target未标注LOCATION_GRAVE，e2克隆自e1同样缺失，详见第47行诊断注释）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c9287078.target)
	e1:SetOperation(c9287078.activate)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
end
-- 定义筛选函数filter1：检查c是否为对方召唤·特殊召唤到怪兽区域且可成为本效果对象的怪兽，并且自己场上还存在另一只符合filter2且可成为对象的魔法师族怪兽。
function c9287078.filter1(c,e,tp)
	return c:IsSummonPlayer(1-tp) and c:IsLocation(LOCATION_MZONE) and c:IsCanBeEffectTarget(e)
		-- 检查自己怪兽区域是否存在至少1只除c外符合filter2条件（表侧表示魔法师族）且可成为本效果对象的怪兽。
		and Duel.IsExistingTarget(c9287078.filter2,tp,LOCATION_MZONE,0,1,c)
end
-- 定义筛选函数filter2：检查卡片是否为表侧表示的魔法师族怪兽。
function c9287078.filter2(c)
	return c:IsFaceup() and c:IsRace(RACE_SPELLCASTER)
end
-- 定义卡片发动时的取对象与检查函数target：确认eg中有满足filter1的对方怪兽，先后选定对方那1只怪兽与自己场上1只表侧表示魔法师族怪兽为对象，并登记送墓操作信息（注：未补充LOCATION_DECK+LOCATION_GRAVE的CATEGORY_SPECIAL_SUMMON操作信息，存在漏标缺陷）。
function c9287078.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	if chk==0 then return eg:IsExists(c9287078.filter1,1,nil,e,tp) end
	-- 向控制者发送选择提示信息：“请选择要送去墓地的卡”（用于选择对方刚召唤·特召的怪兽）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local g1=eg:FilterSelect(tp,c9287078.filter1,1,1,nil,e,tp)
	-- 将选出的对方怪兽g1设为当前连锁的效果对象。
	Duel.SetTargetCard(g1)
	-- 向控制者发送选择提示信息：“请选择要送去墓地的卡”（用于选择自己场上的魔法师族怪兽）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让控制者选择自己怪兽区域1只表侧表示魔法师族怪兽（排除已选的g1）并追加为当前连锁的效果对象。
	local g2=Duel.SelectTarget(tp,c9287078.filter2,tp,LOCATION_MZONE,0,1,1,g1:GetFirst())
	g1:Merge(g2)
	-- 设置本次连锁的送去墓地操作信息，目标为这2只怪兽（数量2）。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g1,2,0,0)
end
-- 定义特殊召唤筛选函数spfilter：检查卡片是否为魔法师族、暗属性且能被本效果特殊召唤的怪兽。
function c9287078.spfilter(c,e,tp)
	return c:IsRace(RACE_SPELLCASTER) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义卡片效果处理函数activate：将仍与本效果关联的2只对象怪兽一起送去墓地；若成功送去2只且均在墓地，且自己怪兽区域有空位、卡组或墓地存在可特殊召唤的暗属性魔法师族怪兽（受王家长眠之谷过滤），则可选择中断时点后从卡组或墓地选1只表侧表示特殊召唤。
function c9287078.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象卡片组，并过滤出处理时仍与本效果保持关联的怪兽。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 检查是否2只对象均仍关联、均成功被效果送去墓地，且2只怪兽送墓后当前均位于墓地（若其中1只离场、不受影响或未进入墓地，则不执行后续特殊召唤，符合官方FAQ裁定）。
	if g:GetCount()==2 and Duel.SendtoGrave(g,REASON_EFFECT)==2 and g:IsExists(Card.IsLocation,2,nil,LOCATION_GRAVE) then
		-- 若自己怪兽区域已无空位，则直接结束后续处理。
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 获取自己卡组与墓地中符合spfilter条件且不受王家长眠之谷效果阻止的怪兽卡片组sg。
		local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c9287078.spfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp)
		-- 若存在可特殊召唤的怪兽，询问控制者是否从自己的卡组·墓地选1只魔法师族·暗属性怪兽特殊召唤。
		if sg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(9287078,0)) then  --"是否从自己的卡组·墓地选1只魔法师族·暗属性怪兽特殊召唤？"
			-- 调用Duel.BreakEffect()中断当前效果，使送墓与后续特殊召唤视为不同时处理（符合官方FAQ裁定）。
			Duel.BreakEffect()
			-- 向控制者发送选择提示信息：“请选择要特殊召唤的卡”。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local tg=sg:Select(tp,1,1,nil)
			-- 将选中的怪兽以表侧表示特殊召唤到自己场上。【真实脚本缺陷 / YGO265】效果处理中包含非取对象从卡组·墓地特殊召唤怪兽，但第6行e1:SetCategory未声明CATEGORY_GRAVE_SPSUMMON（e2克隆自e1同样缺失），且target中未设置包含LOCATION_GRAVE的SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)，会导致《屋敷童》《闭锁世界的冥神》等效果无法正常连锁（参见官方FAQ fid=23215）。正确思路：补充CATEGORY_GRAVE_SPSUMMON并在target中登记卡组·墓地特殊召唤的SetOperationInfo。
			Duel.SpecialSummon(tg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
