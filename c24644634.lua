--ナチュル・ホワイトオーク
-- 效果：
-- 这张卡成为对方的卡的效果的对象时才能发动。把自己场上表侧表示存在的这张卡送去墓地，从自己卡组把2只4星以下的名字带有「自然」的怪兽特殊召唤。这个效果特殊召唤的怪兽不能攻击宣言，自己的结束阶段时破坏。
function c24644634.initial_effect(c)
	-- 这张卡成为对方的卡的效果的对象时才能发动。把自己场上表侧表示存在的这张卡送去墓地，从自己卡组把2只4星以下的名字带有「自然」的怪兽特殊召唤。这个效果特殊召唤的怪兽不能攻击宣言，自己的结束阶段时破坏。【致命缺陷 YGO362】：desfilter 查询的 Flag ID 为 25935625，而注册的是 24644634，导致结束阶段破坏副作用完全失效。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(24644634,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c24644634.spcon)
	e1:SetCost(c24644634.spcost)
	e1:SetTarget(c24644634.sptg)
	e1:SetOperation(c24644634.spop)
	c:RegisterEffect(e1)
end
-- 发动条件函数：检查当前连锁是否为对方效果、是否具有取对象属性，且对象包含这张卡自身。
function c24644634.spcon(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return end
	-- 获取当前连锁（ev）的对象卡片组。
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return g and g:IsContains(e:GetHandler())
end
-- 发动代价函数：检查并将这张卡作为 Cost 送去墓地。
function c24644634.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将表侧表示的这张卡作为代价送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 过滤函数：判定卡片是否为4星以下「自然」怪兽（0x2a）且可以被特殊召唤。
function c24644634.filter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsSetCard(0x2a) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- Target 函数：检查是否不受青眼精灵龙限制、怪兽区有空位且卡组存在至少2只符合条件的「自然」怪兽。
function c24644634.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己怪兽区是否至少有1个空位（因发动时这张卡作为 Cost 离场后会腾出1格）。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组中是否存在至少2只符合条件的4星以下「自然」怪兽。
		and Duel.IsExistingMatchingCard(c24644634.filter,tp,LOCATION_DECK,0,2,nil,e,tp) end
	-- 设置操作信息：预计从自己卡组特殊召唤2只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_DECK)
end
-- Operation 函数：若不受青眼精灵龙限制且自己怪兽区至少有2个空位，则从卡组特召2只4星以下「自然」怪兽，注册 Flag 与不能攻击宣言限制，并注册自己结束阶段破坏的持续效果。
function c24644634.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 检查自己怪兽区可用空位是否小于2，不足则直接终止结算。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 then return end
	-- 获取自己卡组中满足 filter 条件的所有4星以下「自然」怪兽组。
	local g=Duel.GetMatchingGroup(c24644634.filter,tp,LOCATION_DECK,0,nil,e,tp)
	if g:GetCount()>=2 then
		local fid=e:GetHandler():GetFieldID()
		-- 向操作玩家发出提示信息：请选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:Select(tp,2,2,nil)
		-- 将选中的2只「自然」怪兽表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		local tc=sg:GetFirst()
		tc:RegisterFlagEffect(24644634,RESET_EVENT+RESETS_STANDARD,0,0,fid)
		-- 这个效果特殊召唤的怪兽不能攻击宣言。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		tc=sg:GetNext()
		tc:RegisterFlagEffect(24644634,RESET_EVENT+RESETS_STANDARD,0,0,fid)
		local e2=e1:Clone()
		tc:RegisterEffect(e2)
		sg:KeepAlive()
		-- 自己的结束阶段时破坏。（注册持续效果在自己结束阶段破坏特召的怪兽，但因 desfilter 中 Flag ID 写错而失效）。
		local de=Effect.CreateEffect(e:GetHandler())
		de:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		de:SetCode(EVENT_PHASE+PHASE_END)
		de:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		de:SetCountLimit(1)
		de:SetLabel(fid)
		de:SetLabelObject(sg)
		de:SetCondition(c24644634.descon)
		de:SetOperation(c24644634.desop)
		-- 在自己玩家场上注册结束阶段破坏特召怪兽的持续效果 de。
		Duel.RegisterEffect(de,tp)
	end
end
-- 结束阶段破坏筛选函数：按 fid 校验卡片是否带有对应的 FlagEffect 标签。【真实缺陷 YGO362】：硬编码了无关他卡 ID 25935625，与注册的 24644634 不一致。
function c24644634.desfilter(c,fid)
	-- 判断卡片的 FlagEffectLabel(25935625) 是否等于 fid。【真实缺陷 YGO362】：spop 第 47、53 行注册的 FlagEffect ID 是本卡号 24644634，此处却查询了 25935625（疑似复制粘贴漏改卡号），导致该函数永远返回 false，descon 随即删除卡片组并重置效果，自己结束阶段破坏特召怪兽的副作用完全失效。
	return c:GetFlagEffectLabel(25935625)==fid
end
-- 结束阶段破坏效果的 Condition 函数：仅在自己回合判定；若卡片组内已无带对应 fid 标签的怪兽则销毁卡片组并重置自身，否则返回 true。
function c24644634.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 若当前回合玩家不是自己，则返回不触发。
	if Duel.GetTurnPlayer()~=tp then return end
	local g=e:GetLabelObject()
	if not g:IsExists(c24644634.desfilter,1,nil,e:GetLabel()) then
		g:DeleteGroup()
		e:Reset()
		return false
	else return true end
end
-- 结束阶段破坏效果的 Operation 函数：筛选卡片组内带对应 fid 标签的怪兽并以效果破坏。
function c24644634.desop(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	local tg=g:Filter(c24644634.desfilter,nil,e:GetLabel())
	-- 将筛选出的怪兽以效果破坏。
	Duel.Destroy(tg,REASON_EFFECT)
end
