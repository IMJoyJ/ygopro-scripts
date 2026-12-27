--迷宮変化
-- 效果：
-- 给「迷宫壁」装备。把「迷宫壁」和装备的这张卡作为祭品，从卡组把「墙壁之影」特殊召唤。
-- 【静态误报/YGO259】静态分析引擎因卡文出现「迷宫壁」而误匹配到后出字段0x193；但经官方FAQ(cid=4658)确认，本卡装备与解放的均是特定原卡「迷宮壁－ラビリンス・ウォール－」(67284908)而非「迷宫壁」字段，脚本使用IsCode(67284908)符合原卡裁定。
function c64389297.initial_effect(c)
	-- 给「迷宫壁」装备。（装备魔法的发动与选取「迷宫壁」作为装备对象的处理）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c64389297.target)
	e1:SetOperation(c64389297.operation)
	c:RegisterEffect(e1)
	-- 装备限制效果：仅允许装备给卡号为67284908的「迷宫壁」。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(c64389297.eqfilter)
	c:RegisterEffect(e2)
	-- 把「迷宫壁」和装备的这张卡作为祭品，从卡组把「墙壁之影」特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(64389297,0))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCost(c64389297.spcost)
	e3:SetTarget(c64389297.sptg)
	e3:SetOperation(c64389297.spop)
	c:RegisterEffect(e3)
end
-- 装备限制值函数：检查目标卡的卡号是否为67284908（「迷宫壁」）。
function c64389297.eqfilter(e,c)
	return c:IsCode(67284908)
end
-- 装备对象过滤函数：筛选表侧表示且卡号为67284908（「迷宫壁」）的怪兽。
function c64389297.filter(c)
	return c:IsFaceup() and c:IsCode(67284908)
end
-- 发动检查与取对象函数：确认并选择场上1只表侧表示的「迷宫壁」作为装备对象并设置装备操作信息。
function c64389297.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c64389297.filter(chkc) end
	-- 发动条件检查：确认双方怪兽区域是否存在至少1只表侧表示且可成为对象的「迷宫壁」。
	if chk==0 then return Duel.IsExistingTarget(c64389297.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向玩家发送“请选择要装备的卡”的选卡提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从双方怪兽区域选择1只表侧表示的「迷宫壁」作为当前连锁的对象。
	Duel.SelectTarget(tp,c64389297.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置当前连锁的装备操作信息（将这张卡自身作为操作目标）。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 发动处理函数：若自身与对象怪兽仍关联效果且对象表侧表示，则将这张卡装备给该对象。
function c64389297.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的唯一对象怪兽（「迷宫壁」）。
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡装备给指定的「迷宫壁」。
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- 特殊召唤起动效果的代价检查函数：检查这张卡自身与装备对象均能解放，且装备对象由自己控制或带有可额外解放效果。（注：检查了自身可解放，但下方实际只解放了tc未同时解放c）
function c64389297.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local tc=c:GetEquipTarget()
	if chk==0 then return c:IsReleasable() and tc:IsReleasable()
		and (tc:IsControler(tp) or tc:IsHasEffect(EFFECT_EXTRA_RELEASE)) end
	-- 以代价原因解放装备对象「迷宫壁」。（注：脚本此处仅调用了Duel.Release(tc,REASON_COST)，未将这张卡c一同作为祭品解放；虽然装备对象离场后装备卡通常会被规则破坏送墓，但在需要区分“解放送墓”与“规则破坏送墓”的场景下存在偏差，正确做法是同时解放c与tc或用Group一起Release）
	Duel.Release(tc,REASON_COST)
end
-- 特殊召唤过滤函数：筛选卡号为63162310（「墙壁之影」）且能无视召唤条件与苏生限制进行特殊召唤的怪兽。
function c64389297.spfilter(c,e,tp)
	return c:IsCode(63162310) and c:IsCanBeSpecialSummoned(e,0,tp,true,true)
end
-- 特殊召唤起动效果的target函数：确认腾出位置后怪兽区有空位且卡组中有「墙壁之影」，并设置卡组特召操作信息。
function c64389297.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域的可用空位数大于-1（即解放「迷宫壁」后至少有1个空位）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 检查自己卡组中是否存在可特殊召唤的「墙壁之影」。
		and Duel.IsExistingMatchingCard(c64389297.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置当前连锁的特殊召唤操作信息（预计从自己卡组特殊召唤1只怪兽）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 特殊召唤起动效果的处理函数：从自己卡组把1只「墙壁之影」表侧表示特殊召唤并标记完成正规召唤手续。
function c64389297.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若处理时自己怪兽区域没有可用空位则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向玩家发送“请选择要特殊召唤的卡”的选卡提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己卡组选择1只可特殊召唤的「墙壁之影」。
	local g=Duel.SelectMatchingCard(tp,c64389297.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()~=0 then
		-- 无视召唤条件与苏生限制，将所选的「墙壁之影」表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,true,true,POS_FACEUP)
		g:GetFirst():CompleteProcedure()
	end
end
