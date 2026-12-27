--No.3 地獄蝉王ローカスト・キング
-- 效果：
-- 3星怪兽×2
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡的表示形式变更的场合才能发动。从自己的手卡·墓地把1只昆虫族怪兽守备表示特殊召唤。
-- ②：场上的怪兽的效果发动时，把这张卡1个超量素材取除，以那1只怪兽为对象才能发动。那只怪兽的效果无效。那之后，选场上1只昆虫族怪兽，守备力上升500或表示形式变更。
function c4997565.initial_effect(c)
	-- 添加超量召唤手续：使用2只3星怪兽进行叠放召唤
	aux.AddXyzProcedure(c,nil,3,2)
	c:EnableReviveLimit()
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡的表示形式变更的场合才能发动。从自己的手卡·墓地把1只昆虫族怪兽守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(4997565,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_CHANGE_POS)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,4997565)
	e1:SetTarget(c4997565.sptg)
	e1:SetOperation(c4997565.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：场上的怪兽的效果发动时，把这张卡1个超量素材取除，以那1只怪兽为对象才能发动。那只怪兽的效果无效。那之后，选场上1只昆虫族怪兽，守备力上升500或表示形式变更。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(4997565,1))
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,4997566)
	e2:SetCondition(c4997565.discon)
	e2:SetCost(c4997565.discost)
	e2:SetTarget(c4997565.distg)
	e2:SetOperation(c4997565.disop)
	c:RegisterEffect(e2)
end
-- 登记这张卡的「No.」编号为3
aux.xyz_number[4997565]=3
-- 特殊召唤过滤函数：判断是否为昆虫族怪兽且能以表侧守备表示特殊召唤
function c4997565.spfilter(c,e,tp)
	return c:IsRace(RACE_INSECT) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ①效果目标函数：检查自己是否有空怪兽区且手卡·墓地存在可守备表示特殊召唤的昆虫族怪兽
function c4997565.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上在当前状态下是否有可用怪兽区（超过0个）
	if chk==0 then return Duel.GetMZoneCount(tp)>0 and
		-- 检查自己墓地或手卡是否存在至少1只符合条件的昆虫族怪兽
		Duel.IsExistingMatchingCard(c4997565.spfilter,tp,LOCATION_GRAVE+LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记操作信息：预计从自己墓地·手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_HAND)
end
-- ①效果处理函数：从自己手卡·墓地选1只昆虫族怪兽以表侧守备表示特殊召唤（墓地对象受王家长眠之谷影响过滤）
function c4997565.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次确认自己是否有可用怪兽区，没有则中止
	if Duel.GetMZoneCount(tp)<=0 then return end
	-- 向自己玩家发送提示信息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在手卡·墓地选择1只符合条件的昆虫族怪兽（使用 aux.NecroValleyFilter 避开王谷封锁）
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c4997565.spfilter),tp,LOCATION_GRAVE+LOCATION_HAND,0,1,1,nil,e,tp)
	if #g==0 then return end
	-- 将选中的怪兽以表侧守备表示特殊召唤到自己场上
	Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ②效果发动条件：连锁的效果是怪兽效果且其发动位置位于怪兽区
function c4997565.discon(e,tp,eg,ep,ev,re,r,rp)
	return re:IsActiveType(TYPE_MONSTER)
		-- 检查触发连锁 ev 的发动位置是否位于场上怪兽区（LOCATION_MZONE）
		and Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)==LOCATION_MZONE
end
-- ②效果发动代价：检查自身能否取除1个超量素材作为cost，并取除1个超量素材
function c4997565.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 后续效果过滤函数：场上表侧表示的昆虫族怪兽，且拥有可上升守备力的条件（守备力>=0，排除连接怪兽）或可变更表示形式
function c4997565.cfilter(c)
	return c:IsRace(RACE_INSECT) and c:IsFaceup() and (c:IsDefenseAbove(0) or c:IsCanChangePosition())
end
-- ②效果目标函数：校验场上存在可操作的昆虫族怪兽，且连锁的怪兽尚未无效、与该效果关联且能成为效果对象
function c4997565.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local tc=re:GetHandler()
	-- 检查双方怪兽区是否存在至少1只符合 cfilter 的昆虫族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c4997565.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		and not tc:IsDisabled() and tc:IsRelateToEffect(re) and tc:IsCanBeEffectTarget(e) end
	-- 将连锁发动的怪兽设为当前效果的对象
	Duel.SetTargetCard(tc)
end
-- ②效果处理函数：无效对象怪兽的效果，之后选场上1只昆虫族怪兽使守备力上升500或变更表示形式（注意内部注册 e2 时存在误写 e1:SetProperty 的缺陷）
function c4997565.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsCanBeDisabledByEffect(e) then
		-- 使与对象怪兽相关的连锁效果无效化，直至其变成里侧表示或离开连锁重置
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 那只怪兽的效果无效。（赋予 EFFECT_DISABLE_EFFECT 效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_DISABLE_EFFECT)
		e1:SetValue(RESET_TURN_SET)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 那只怪兽的效果无效。（赋予 EFFECT_DISABLE 效果；注意其内部误将 SetProperty 写到了 e1 上）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实缺陷/YGO324】复制粘贴漏改变量名：此处应为 e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)，却误写成了已于第79行完成注册的 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)，导致 e2（EFFECT_DISABLE）未获得 EFFECT_FLAG_CANNOT_DISABLE 标志，在某些抗性/无效交互下可能被错误影响
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetCode(EFFECT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		-- 检查双方怪兽区是否仍存在符合 cfilter 的昆虫族怪兽
		if Duel.IsExistingMatchingCard(c4997565.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) then
			-- 中断当前效果处理，使后续对昆虫族怪兽的强化/变姿与无效效果视为不同时处理
			Duel.BreakEffect()
			-- 向自己玩家发送提示信息：请选择要操作的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
			-- 让自己在双方怪兽区选择1只符合条件的昆虫族怪兽
			local g=Duel.SelectMatchingCard(tp,c4997565.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
			-- 让自己选择适用选项：守备力上升500 或 表示形式变更
			local opt=Duel.SelectOption(tp,aux.Stringid(4997565,2),aux.Stringid(4997565,3))  --"守备力上升/表示形式变更"
			if opt==0 then
				-- 那之后，选场上1只昆虫族怪兽，守备力上升500
				local e3=Effect.CreateEffect(c)
				e3:SetType(EFFECT_TYPE_SINGLE)
				e3:SetCode(EFFECT_UPDATE_DEFENSE)
				e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e3:SetReset(RESET_EVENT+RESETS_STANDARD)
				e3:SetValue(500)
				g:GetFirst():RegisterEffect(e3)
			else
				-- 将选中的昆虫族怪兽变更表示形式（表攻↔表守、里攻↔里守；因过滤要求表侧表示，实际为表攻↔表守）
				Duel.ChangePosition(g,POS_FACEUP_DEFENSE,POS_FACEDOWN_ATTACK,POS_FACEUP_ATTACK,POS_FACEDOWN_DEFENSE)
			end
		end
	end
end
