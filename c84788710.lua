--竜の骸歌
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：等级合计直到变成仪式召唤的怪兽的等级合计以上为止，让自己·对方的墓地的昆虫族·龙族怪兽回到卡组，从手卡把昆虫族仪式怪兽任意数量仪式召唤。
-- ②：这张卡在墓地存在的场合，从自己的手卡·场上（表侧表示）把1只昆虫族怪兽送去墓地才能发动。这张卡加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：注册①从手卡仪式召唤昆虫族仪式怪兽并把双方墓地昆虫族·龙族怪兽回卡组的效果 e1，以及②在墓地送墓1只昆虫族怪兽回收自身加入手卡的效果 e2。
function s.initial_effect(c)
	-- ①：等级合计直到变成仪式召唤的怪兽的等级合计以上为止，让自己·对方的墓地的昆虫族·龙族怪兽回到卡组，从手卡把昆虫族仪式怪兽任意数量仪式召唤。（这个卡名的①的效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的场合，从自己的手卡·场上（表侧表示）把1只昆虫族怪兽送去墓地才能发动。这张卡加入手卡。（这个卡名的②的效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"加入手卡"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- 素材过滤函数：筛选墓地中拥有等级（Lv>0）、种族为昆虫族或龙族且能够返回卡组的怪兽。
function s.mfilter(c)
	return c:GetLevel()>0 and c:IsRace(RACE_INSECT+RACE_DRAGON) and c:IsAbleToDeck()
end
-- 仪式怪兽过滤函数：检查 c 是否为昆虫族仪式怪兽且能够以仪式召唤方式特殊召唤（不无视召唤条件、无视苏生限制）。
function s.rfilter(c,e,tp,mg)
	if not c:IsRace(RACE_INSECT) or not c:IsType(TYPE_RITUAL)
		or not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true) then return false end
	local mg2=mg:Clone()
	if c.mat_filter then
		mg2=mg:Filter(c.mat_filter,nil,tp)
	end
	return s.rgreater(mg2,c:GetLevel(),c)
end
-- ①效果的发动检查与信息登记函数：验证怪兽区有空位且手卡中存在可用双方墓地素材满足等级要求的昆虫族仪式怪兽，登记特召与回卡组操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 发动合法性检查：若自己怪兽区没有可用空格（==0），则无法发动。
		if Duel.GetLocationCount(tp,LOCATION_MZONE)==0 then return false end
		-- 获取双方墓地中所有满足 mfilter 条件的昆虫族·龙族怪兽作为候选仪式素材组。
		local mg=Duel.GetMatchingGroup(s.mfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,nil)
		-- 确认自己手卡中存在至少1只可以用上述墓地素材组进行仪式召唤的昆虫族仪式怪兽。
		return Duel.IsExistingMatchingCard(s.rfilter,tp,LOCATION_HAND,0,1,nil,e,tp,mg)
	end
	-- 登记本连锁的操作信息：将从自己手卡特殊召唤至少1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
	-- 登记本连锁的操作信息：将从墓地把卡片返回卡组（CATEGORY_TODECK，数量不定故填0）。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,tp,LOCATION_GRAVE)
end
-- 仪式怪兽组合校验函数：计算已选仪式怪兽组合 g 的等级合计 lv，若对其中任意1只仪式怪兽 tc，墓地素材组 mg 能凑出等级合计>=lv 且满足仪式素材冗余规则，则返回 true。
function s.gcheck(g,mg)
	local res=false
	local lv=g:GetSum(Card.GetLevel)
	-- 遍历当前选中的仪式怪兽组合 g 中的每一只怪兽。
	for tc in aux.Next(g) do
		if s.rgreater(mg,lv,tc) then
			return true
		end
	end
	return false
end
-- 已选素材校验函数：计算目标仪式怪兽组 sg 的等级合计 lv，检查当前素材组 g 是否满足 CheckWithSumGreater 仪式等级合计要求。
function s.rsgcheck(g,sg)
	local res=false
	local lv=sg:GetSum(Card.GetLevel)
	-- 遍历目标仪式怪兽组 sg 中的每一只怪兽。
	for tc in aux.Next(sg) do
		-- 将当前已选素材组 g 设为必选卡，供随后的 CheckWithSumGreater 进行等级判定。
		Duel.SetSelectedCard(g)
		if g:CheckWithSumGreater(Card.GetRitualLevel,lv,tc) then
			return true
		end
	end
	return false
end

-- 获取素材怪兽 mc 对仪式怪兽 tc 的仪式等级列表（拆分 GetRitualLevel 的低16位与高16位，兼容如“仪式djinn/双等级素材”等特殊情况）。
function s.rlevels(mc,tc)
	local v=mc:GetRitualLevel(tc)
	local lo=v&0xffff
	local hi=v>>16
	if hi==0 or hi==lo then return {lo} end
	return {lo,hi}
end
-- 动态规划可行性判定函数：判断在必选素材列表 must 与可选素材列表 more 中，是否存在某个子集在满足仪式规则（不浪费任何单张素材、等级和>=lv）的前提下完成凑数。
function s.rcan(must,more,lv)
	local floors={}
	for _,t in ipairs({must,more}) do
		for _,ls in ipairs(t) do
			for _,v in ipairs(ls) do floors[v]=true end
		end
	end
	for m in pairs(floors) do
		local top=lv+m-1
		local reach={[0]=true}
		for _,ls in ipairs(must) do
			local nr={}
			for n=0,top do
				if reach[n] then
					for _,v in ipairs(ls) do
						if v>=m and n+v<=top then nr[n+v]=true end
					end
				end
			end
			reach=nr
		end
		local count,two={},{}
		for _,ls in ipairs(more) do
			local a,b=ls[1],ls[2]
			if a<m then a=nil end
			if b and b<m then b=nil end
			if a and b then
				two[#two+1]=ls
			elseif a or b then
				local v=a or b
				count[v]=(count[v] or 0)+1
			end
		end
		for v,k in pairs(count) do
			local used={}
			for n=0,top do
				if reach[n] then
					used[n]=0
				elseif n>=v and reach[n-v] and used[n-v]<k then
					reach[n]=true
					used[n]=used[n-v]+1
				end
			end
		end
		for _,ls in ipairs(two) do
			for n=top,0,-1 do
				if reach[n] then
					for _,v in ipairs(ls) do
						if v>=m and n+v<=top then reach[n+v]=true end
					end
				end
			end
		end
		for n=lv,top do
			if reach[n] then return true end
		end
	end
	return false
end
-- 辅助函数：收集墓地素材组 mg 中每张卡对目标仪式怪兽 tc 的可选仪式等级，并调用 s.rcan 判定能否凑够等级 lv。
function s.rgreater(mg,lv,tc)
	local more={}
	-- 遍历素材组 mg，提取每张素材怪兽对 tc 的仪式等级候选值并加入 more 列表。
	for mc in aux.Next(mg) do more[#more+1]=s.rlevels(mc,tc) end
	return s.rcan({},more,lv)
end
-- 候选素材计算函数：在尚未选择的素材池中逐一测试，筛出加入后仍有可能达成仪式等级要求的卡片集合。
function s.rcandidates(mg,sg,rg,lvs,keys,lv)
	local cg=Group.CreateGroup()
	local pool,sel={},{}
	-- 将尚未选择的剩余素材（mg-sg）收集到 pool 数组中。
	for mc in aux.Next(mg-sg) do pool[#pool+1]=mc end
	-- 将已经选中的素材 sg 收集到 sel 数组中。
	for mc in aux.Next(sg) do sel[#sel+1]=mc end
	local known={}
	for _,mc in ipairs(pool) do
		local ok=known[keys[mc]]
		if ok==nil then
			ok=false
			-- 遍历目标仪式怪兽组 rg，只要对其中至少1只怪兽存在可行方案即认为该素材可选。
			for tc in aux.Next(rg) do
				local must,more={lvs[tc][mc]},{}
				for _,c in ipairs(sel) do must[#must+1]=lvs[tc][c] end
				for _,c in ipairs(pool) do
					if c~=mc then more[#more+1]=lvs[tc][c] end
				end
				if s.rcan(must,more,lv) then
					ok=true
					break
				end
			end
			known[keys[mc]]=ok
		end
		if ok then cg:AddCard(mc) end
	end
	return cg
end
-- 自定义仪式素材多选交互函数：基于 SelectUnselect 循环让玩家从素材池 mg 中选择总等级大于等于仪式怪兽组 rg 等级合计且无多余浪费的素材集合。
function s.rselect(mg,tp,rg)
	local min,max=1,99
	local lv=rg:GetSum(Card.GetLevel)
	local sg=Group.CreateGroup()
	-- 清空并取出此前由 Duel.SetSelectedCard 预置的必选卡片组。
	local fg=Duel.GrabSelectedCard()
	if #fg>max or #(mg+fg)<min then return nil end
	local lvs,keys={},{}
	-- 为目标仪式怪兽组 rg 中的每只怪兽初始化其仪式等级缓存表。
	for tc in aux.Next(rg) do lvs[tc]={} end
	-- 遍历全部可选素材与预置必选素材以预计算等级表与去重键。
	for mc in aux.Next(mg+fg) do
		local parts={}
		-- 针对每只目标仪式怪兽计算当前素材对应的仪式等级列表并拼装缓存键。
		for tc in aux.Next(rg) do
			local ls=s.rlevels(mc,tc)
			lvs[tc][mc]=ls
			parts[#parts+1]=table.concat(ls,"/")
		end
		keys[mc]=table.concat(parts,",")
	end
	-- 将预置必选卡片依次标记为已选中状态。
	for _ in aux.Next(fg) do
		fg:SelectUnselect(sg,tp,false,false,min,max)
	end
	sg:Merge(fg)
	local finish=(#sg>=min and #sg<=max and s.rsgcheck(sg,rg))
	while #sg<max do
		local cg=s.rcandidates(mg,sg,rg,lvs,keys,lv)
		finish=(#sg>=min and #sg<=max and s.rsgcheck(sg,rg))
		if #cg==0 then break end
		local cancel=not finish
		local tc=cg:SelectUnselect(sg,tp,finish,cancel,min,max)
		if not tc then break end
		if not fg:IsContains(tc) then
			if not sg:IsContains(tc) then
				sg:AddCard(tc)
				if #sg==max then finish=true end
			else
				sg:RemoveCard(tc)
			end
		else
			return nil
		end
	end
	if finish then
		return sg
	else
		return nil
	end
end
-- ①效果的处理函数：支持从手卡任意数量仪式召唤昆虫族怪兽并从双方墓地选素材回卡组；允许在选素材阶段取消重选（goto cancel）；若存在青眼精灵龙限制则最多只能特召1只。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	::cancel::
	-- 获取发动玩家自己怪兽区域的可用空格数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	if ft==0 then return end
	-- 获取双方墓地中所有满足 mfilter 且不受王家长眠之谷（NecroValleyFilter）影响的候选仪式素材。
	local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.mfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,nil)
	-- 获取自己手卡中当前可用上述素材完成仪式召唤的所有昆虫族仪式怪兽。
	local tg=Duel.GetMatchingGroup(s.rfilter,tp,LOCATION_HAND,0,nil,e,tp,mg)
	if tg:GetCount()==0 then return end
	-- 向发动玩家发送提示信息，要求选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local sg=tg:SelectSubGroup(tp,s.gcheck,false,1,ft,mg)
	-- 判断选中的仪式怪兽组 sg 数量是否大于0。【潜在风险/YGO308】：SelectSubGroup 在无合法子集或取消/异常时返回 nil，此处未做空值保护直接调用 sg:GetCount() 会触发 nil 报错；虽前面校验过 tg:GetCount()>0 且 cancelable=false 通常非空，规范写法应改为 if sg and sg:GetCount()>0 then。
	if sg:GetCount()>0 then
		-- 遍历选中的仪式怪兽组 sg，根据各自可能存在的 mat_filter 过滤或剔除可用素材。
		for tc in aux.Next(sg) do
			if tc.mat_filter then
				mg=mg:Filter(tc.mat_filter,tc,tp)
			else
				mg:RemoveCard(tc)
			end
		end
		-- 向发动玩家发送提示信息，要求选择要返回卡组的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		local mat=s.rselect(mg,tp,sg)
		if not mat then goto cancel end
		-- 遍历选中的仪式怪兽组 sg，为其绑定本次选定的仪式素材 mat。
		for tc in aux.Next(sg) do
			tc:SetMaterial(mat)
		end
		-- 向双方玩家显示选中的回卡组素材 mat 的选择提示动画。
		Duel.HintSelection(mat)
		-- 将选中的墓地素材以效果/素材/仪式原因返回各自持有者卡组并洗牌（SEQ_DECKSHUFFLE）。
		Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)
		-- 中断当前效果处理，使素材回卡组与之后的仪式召唤视为不同时处理。
		Duel.BreakEffect()
		-- 将选中的昆虫族仪式怪兽以仪式召唤方式（SUMMON_TYPE_RITUAL）表侧表示特殊召唤到自己场上（无视苏生限制）。
		Duel.SpecialSummon(sg,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
		-- 遍历刚特殊召唤的仪式怪兽，逐一调用 CompleteProcedure 使其完成正规召唤手续。
		for tc in aux.Next(sg) do
			tc:CompleteProcedure()
		end
	end
end
-- ②效果代价过滤函数：筛选手卡或自己场上表侧表示（IsFaceupEx）、种族为昆虫族且能够作为代价送去墓地的怪兽。
function s.cfilter(c)
	return c:IsFaceupEx() and c:IsRace(RACE_INSECT) and c:IsAbleToGraveAsCost()
end
-- ②效果的代价函数：确认手卡或自己场上存在表侧表示的昆虫族怪兽，让玩家选1只作为代价送去墓地。
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认自己手卡·怪兽区是否存在至少1只满足 cfilter 条件的昆虫族怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家发送提示信息，要求选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让发动玩家从自己手卡·怪兽区选择1只满足 cfilter 条件的昆虫族怪兽。
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil)
	-- 将选中的昆虫族怪兽以代价原因（REASON_COST）送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- ②效果的发动检查与信息登记函数：确认墓地的这张卡能够加入手卡并登记回手操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 登记本连锁的操作信息：将这张卡加入发动玩家手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ②效果的处理函数：若这张卡仍与当前连锁有联系且不受王家长眠之谷限制，则将其加入手卡。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身是否仍与当前连锁有联系且不受王家长眠之谷（NecroValleyFilter）阻挡。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将墓地的这张卡以效果原因加入发动玩家手卡。
		Duel.SendtoHand(e:GetHandler(),nil,REASON_EFFECT)
	end
end
