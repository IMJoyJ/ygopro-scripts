--ヴァイロン・ポリトープ
-- 效果：
-- 选择当作装备卡使用在自己场上存在的名字带有「大日」的怪兽卡任意数量发动。选择的卡表侧守备表示特殊召唤。这个效果特殊召唤的怪兽从场上离开的场合从游戏中除外。
function c65659181.initial_effect(c)
	-- 选择当作装备卡使用在自己场上存在的名字带有「大日」的怪兽卡任意数量发动。选择的卡表侧守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c65659181.sptg)
	e1:SetOperation(c65659181.spop)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选表侧表示、字段为「大日」(0x30)且可以表侧守备表示特殊召唤的卡
function c65659181.filter(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0x30) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 效果对象与发动校验函数：确认己方主要怪兽格有空位且魔法与陷阱区域存在至少1张符合条件的「大日」卡
function c65659181.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(tp) and c65659181.filter(chkc,e,tp) end
	-- 确认己方主要怪兽区域有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认己方魔陷区存在至少1张满足条件的「大日」卡
		and Duel.IsExistingTarget(c65659181.filter,tp,LOCATION_SZONE,0,1,nil,e,tp) end
	-- 获取己方主要怪兽区域当前的可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从己方魔陷区选择1张至可用空位数（受青眼精灵龙影响时最多1张）的「大日」卡作为对象
	local g=Duel.SelectTarget(tp,c65659181.filter,tp,LOCATION_SZONE,0,1,ft,nil,e,tp)
	-- 设置连锁操作信息：声明本效果将特殊召唤所选全部对象卡
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,g:GetCount(),0,0)
end
-- 处理时过滤函数：筛选仍与本效果相关联且可表侧守备表示特殊召唤的对象卡
function c65659181.spfilter(c,e,tp)
	return c:IsRelateToEffect(e) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 效果处理函数：按可用格数（及青眼精灵龙限制）表侧守备表示特殊召唤对象卡并施加离场除外重定向；若可用格数不足，则玩家选择部分特召并将剩余对象送入墓地
function c65659181.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果处理时己方主要怪兽区域的可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if ft>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 获取发动时指定的全部对象卡组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=g:Filter(c65659181.spfilter,nil,e,tp)
	if sg:GetCount()<=ft then
		local tc=sg:GetFirst()
		while tc do
			-- 分步将对象卡以表侧守备表示特殊召唤到己方场上
			Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
			-- 这个效果特殊召唤的怪兽从场上离开的场合从游戏中除外。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			-- 【真缺陷/YGO340】动态施加的单卡离场重定向效果缺少 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)；若该怪兽在离场前被「技能抽取」等效果无效，将无法正确触发离场除外而错误送去墓地
			e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
			e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
			e1:SetValue(LOCATION_REMOVED)
			tc:RegisterEffect(e1,true)
			tc=sg:GetNext()
		end
		-- 结束分步特殊召唤流程，完成所有特殊召唤并触发相应时点
		Duel.SpecialSummonComplete()
	else
		-- 提示玩家选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local fg=sg:Select(tp,ft,ft,nil)
		local tc=fg:GetFirst()
		while tc do
			-- 分步将玩家选取的卡以表侧守备表示特殊召唤到己方场上
			Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
			-- 这个效果特殊召唤的怪兽从场上离开的场合从游戏中除外。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			-- 【真缺陷/YGO340】与第43行分支相同，此处动态施加的离场重定向效果同样缺少 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)，若该怪兽离场前效果被无效将无法正确重定向至除外区
			e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
			e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
			e1:SetValue(LOCATION_REMOVED)
			tc:RegisterEffect(e1,true)
			tc=fg:GetNext()
		end
		-- 结束分步特殊召唤流程，完成所有特殊召唤并触发相应时点
		Duel.SpecialSummonComplete()
		sg:Sub(fg)
		-- 将因可用怪兽格不足而未能特殊召唤的剩余对象卡送去墓地（注：此处属处理时格数不足的规则兜底分支，发动时无法确定会发生送墓，因此SetCategory未包含CATEGORY_TOGRAVE属合法写法，YGO402为静态误报）
		Duel.SendtoGrave(sg,REASON_EFFECT)
	end
end
