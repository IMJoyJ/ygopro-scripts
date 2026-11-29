--ゴーストリック・アート
local s,id,o=GetID()
-- 卡片初始化函数，注册①效果（解放并从卡组特殊召唤「鬼计」怪兽）与②效果（墓地除外将里侧「鬼计」怪兽翻为表侧守备表示）
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：把自己手卡以及自己·对方场上表侧表示的「鬼计」怪兽合计最多2只解放，从卡组把解放数量的「鬼计」怪兽（同名卡最多1张）表侧守备表示或里侧守备表示特殊召唤。这张卡的发动后，直到回合结束时自己不是暗属性怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_RELEASE+CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。选自己场上1只里侧守备表示的「鬼计」怪兽变成表侧守备表示。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_POSITION)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 设置②效果的发动代价为把墓地的这张卡除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.postg)
	e2:SetOperation(s.posop)
	c:RegisterEffect(e2)
end
-- 过滤可解放的怪兽：属于「鬼计」字段的怪兽，且为自己控制或表侧表示
function s.rfilter(c,tp)
	return c:IsSetCard(0x8d) and c:IsType(TYPE_MONSTER)
		and (c:IsControler(tp) or c:IsFaceup())
end
-- 过滤可从卡组特殊召唤的怪兽：可守备表示特殊召唤的「鬼计」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x8d) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_DEFENSE)
end
-- 获取当前可被效果解放（包含手卡）且满足条件的「鬼计」怪兽卡片组
function s.getrg(tp)
	-- 从含手卡的可效果解放卡片组中筛选符合条件的「鬼计」怪兽
	return Duel.GetReleaseGroup(tp,true,REASON_EFFECT):Filter(s.rfilter,nil,tp)
end
-- 计算本次最多可解放的怪兽数量（不超过卡组可特殊召唤的「鬼计」怪兽不同卡名数、青眼精灵龙限制及上限2只）
function s.getmax(e,tp)
	-- 统计卡组中可特殊召唤的「鬼计」怪兽的不同卡名种类数量
	local max=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK,0,nil,e,tp):GetClassCount(Card.GetCode)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then max=math.min(max,1) end
	return math.min(max,2)
end
-- 检查选中的卡片组g解放后，自己怪兽区可用空位是否足够特殊召唤对应数量的怪兽
function s.rcheck(g,tp)
	-- 判断卡片组g离场后自己场上的可用怪兽区数量是否不少于g的张数
	return Duel.GetMZoneCount(tp,g)>=#g
end
-- ①效果的目标函数：校验可解放与可特殊召唤条件，并登记解放与特殊召唤的操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local max=s.getmax(e,tp)
		return max>0 and s.getrg(tp):CheckSubGroup(s.rcheck,1,max,tp)
	end
	-- 登记从手卡或怪兽区解放1只以上怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_RELEASE,nil,1,tp,LOCATION_HAND+LOCATION_MZONE)
	-- 登记从卡组特殊召唤1只以上怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：选卡解放并从卡组守备表示特殊召唤同数量的卡名不同「鬼计」怪兽，随后施加暗属性特殊召唤限制
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local max=s.getmax(e,tp)
	if max>0 then
		-- 向发动玩家发送选择要解放的卡的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
		local sg=s.getrg(tp):SelectSubGroup(tp,s.rcheck,false,1,max,tp)
		-- 以效果解放选中的卡片组sg并记录实际解放的数量ct
		local ct=sg and Duel.Release(sg,REASON_EFFECT) or 0
		-- 若成功解放了怪兽，则立即刷新场上状态信息
		if ct>0 then Duel.AdjustAll() end
		-- 确认实际解放数量大于0，且不超过当前怪兽区空位数与最大可特殊召唤数量上限
		if ct>0 and ct<=Duel.GetLocationCount(tp,LOCATION_MZONE) and ct<=s.getmax(e,tp) then
			-- 获取卡组中所有符合特殊召唤条件的「鬼计」怪兽卡片组
			local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK,0,nil,e,tp)
			-- 向发动玩家发送选择要特殊召唤的卡的提示信息
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			-- 从卡组中选择ct只卡名互不相同的「鬼计」怪兽
			local tg=g:SelectSubGroup(tp,aux.dncheck,false,ct,ct)
			local posmap={}
			local cg=Group.CreateGroup()
			-- 遍历选中的待特殊召唤怪兽，逐只决定其特殊召唤表示形式
			for sc in aux.Next(tg) do
				local spos=0
				if sc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) then spos=spos+POS_FACEUP_DEFENSE end
				if sc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE) then spos=spos+POS_FACEDOWN_DEFENSE end
				-- 让发动玩家从可选的表侧或里侧守备表示中选择该怪兽的特殊召唤表示形式
				local pos=Duel.SelectPosition(tp,sc,spos)
				posmap[sc]=pos
				if pos==POS_FACEDOWN_DEFENSE then cg:AddCard(sc) end
			end
			-- 若有2只怪兽均以里侧守备表示特殊召唤，则在特殊召唤前向对方展示确认以证明卡名不同
			if #cg==2 then Duel.ConfirmCards(1-tp,cg) end
			local fg=Group.CreateGroup()
			-- 再次遍历选中的怪兽并分步执行特殊召唤
			for sc in aux.Next(tg) do
				local pos=posmap[sc]
				-- 逐只以选定表示形式特殊召唤怪兽，并判断该怪兽是否以里侧守备表示成功特殊召唤
				if Duel.SpecialSummonStep(sc,0,tp,tp,false,false,pos) and pos==POS_FACEDOWN_DEFENSE then
					fg:AddCard(sc)
				end
			end
			-- 统一完成所有分步特殊召唤的结算处理
			Duel.SpecialSummonComplete()
			-- 若仅有1只怪兽以里侧守备表示特殊召唤，则在特殊召唤完成后向对方展示确认该卡
			if #fg==1 then Duel.ConfirmCards(1-tp,fg) end
		end
	end
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 这张卡的发动后，直到回合结束时自己不是暗属性怪兽不能特殊召唤。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetTargetRange(1,0)
		e1:SetTarget(s.splimit)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 为发动玩家注册直到回合结束时有效的暗属性特殊召唤限制效果
		Duel.RegisterEffect(e1,tp)
	end
end
-- 特殊召唤限制的过滤函数：禁止特殊召唤非暗属性的怪兽
function s.splimit(e,c)
	return not c:IsAttribute(ATTRIBUTE_DARK)
end
-- 过滤②效果的目标怪兽：里侧守备表示且可改变表示形式的「鬼计」怪兽
function s.posfilter(c)
	return c:IsPosition(POS_FACEDOWN_DEFENSE) and c:IsSetCard(0x8d) and c:IsCanChangePosition()
end
-- ②效果的目标函数：检查自己场上是否存在符合条件的里侧「鬼计」怪兽并登记表示形式变更操作信息
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己怪兽区存在可改变表示形式的里侧守备表示「鬼计」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.posfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 登记自己怪兽区1只怪兽改变表示形式的操作信息
	Duel.SetOperationInfo(0,CATEGORY_POSITION,nil,1,tp,LOCATION_MZONE)
end
-- ②效果的处理函数：选自己场上1只里侧守备表示「鬼计」怪兽变成表侧守备表示
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家发送选择要改变表示形式的怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 从自己怪兽区选择1只满足条件的里侧守备表示「鬼计」怪兽
	local g=Duel.SelectMatchingCard(tp,s.posfilter,tp,LOCATION_MZONE,0,1,1,nil)
	if #g>0 then
		-- 为选中的里侧怪兽播放广义取对象提示动画
		Duel.HintSelection(g)
		-- 将选中的怪兽变更为表侧守备表示
		Duel.ChangePosition(g,POS_FACEUP_DEFENSE)
	end
end
