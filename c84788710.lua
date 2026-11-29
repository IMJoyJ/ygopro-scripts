--竜の骸歌
local s,id,o=GetID()
-- 初始化卡片效果：注册把手卡昆虫族仪式怪兽仪式召唤的魔法发动效果（e1），以及墓地送墓昆虫族怪兽回收自身的起动效果（e2）。
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：等级合计直到变成仪式召唤的怪兽的等级以上为止，把双方墓地的昆虫族·龙族怪兽回到卡组，从手卡把昆虫族仪式怪兽任意数量仪式召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的场合，从手卡以及自己场上的表侧表示怪兽之中把1只昆虫族怪兽送去墓地才能发动。这张卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- 仪式素材过滤函数：筛选墓地中拥有等级、为昆虫族或龙族且可以返回卡组的怪兽。
function s.mfilter(c)
	return c:GetLevel()>0 and c:IsRace(RACE_INSECT+RACE_DRAGON) and c:IsAbleToDeck()
end
-- 仪式怪兽过滤函数前半部分：检查怪兽是否为昆虫族仪式怪兽且可进行仪式召唤。
function s.rfilter(c,e,tp,mg)
	if not c:IsRace(RACE_INSECT) or not c:IsType(TYPE_RITUAL)
		or not c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true) then return false end
	local mg2=mg:Clone()
	if c.mat_filter then
		mg2=mg:Filter(c.mat_filter,nil,tp)
	end
	return s.rgreater(mg2,c:GetLevel(),c)
end
-- 效果①的目标函数：检查怪兽区空位及手卡是否存在能以双方墓地素材仪式召唤的昆虫族仪式怪兽，并登记操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 检查玩家tp的主要怪兽区是否有可用空位，无空位则返回false。
		if Duel.GetLocationCount(tp,LOCATION_MZONE)==0 then return false end
		-- 获取双方墓地中所有满足s.mfilter条件的昆虫族或龙族怪兽卡片组。
		local mg=Duel.GetMatchingGroup(s.mfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,nil)
		-- 检查玩家tp的手卡中是否存在至少1只满足s.rfilter条件的仪式怪兽。
		return Duel.IsExistingMatchingCard(s.rfilter,tp,LOCATION_HAND,0,1,nil,e,tp,mg)
	end
	-- 向引擎声明本次连锁将从tp的手卡特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
	-- 向引擎声明本次连锁将把墓地的卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,tp,LOCATION_GRAVE)
end
-- 仪式目标组校验函数：判断给定素材组mg是否能满足仪式怪兽子集g的合计等级要求。
function s.gcheck(g,mg)
	local res=false
	local lv=g:GetSum(Card.GetLevel)
	-- 遍历仪式怪兽组g中的每一只怪兽tc，检查素材能否适配其合计等级。
	for tc in aux.Next(g) do
		if s.rgreater(mg,lv,tc) then
			return true
		end
	end
	return false
end
-- 最终素材校验函数：检查已选素材g是否满足所选全部仪式怪兽sg的仪式等级合计要求。
function s.rsgcheck(g,sg)
	local res=false
	local lv=sg:GetSum(Card.GetLevel)
	-- 遍历已选仪式怪兽组sg中的每一只怪兽tc进行等级总和校验。
	for tc in aux.Next(sg) do
		-- 通过Duel.SetSelectedCard将已选素材组g标记为当前已选卡片供CheckWithSumGreater校验。
		Duel.SetSelectedCard(g)
		if g:CheckWithSumGreater(Card.GetRitualLevel,lv,tc) then
			return true
		end
	end
	return false
end

-- 获取素材mc对仪式怪兽tc可提供的仪式等级列表（拆分低16位与高16位的双等级值）。
function s.rlevels(mc,tc)
	local v=mc:GetRitualLevel(tc)
	local lo=v&0xffff
	local hi=v>>16
	if hi==0 or hi==lo then return {lo} end
	return {lo,hi}
end
-- 仪式等级可达性动态规划函数前半部分：收集必选与可选素材的所有可能等级作为枚举下限。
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
-- 仪式素材等级检验入口函数前半部分：将素材组mg中每张卡的可选仪式等级整理成列表。
function s.rgreater(mg,lv,tc)
	local more={}
	-- 遍历素材组mg中的每张卡mc，计算其对仪式怪兽tc的等级贡献并存入more列表。
	for mc in aux.Next(mg) do more[#more+1]=s.rlevels(mc,tc) end
	return s.rcan({},more,lv)
end
-- 候选素材筛选函数前半部分：创建候选组cg，并将未选池pool与已选组sel拆分为列表。
function s.rcandidates(mg,sg,rg,lvs,keys,lv)
	local cg=Group.CreateGroup()
	local pool,sel={},{}
	-- 遍历尚未选择的素材卡（mg减去sg），将其加入候选池pool。
	for mc in aux.Next(mg-sg) do pool[#pool+1]=mc end
	-- 遍历已经选择的素材卡sg，将其加入已选列表sel。
	for mc in aux.Next(sg) do sel[#sel+1]=mc end
	local known={}
	for _,mc in ipairs(pool) do
		local ok=known[keys[mc]]
		if ok==nil then
			ok=false
			-- 遍历待仪式召唤的怪兽组rg，验证加入当前候选卡mc后是否仍能凑足合计等级。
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
-- 交互式仪式素材选择函数前半部分：初始化上下限、总等级需求、已选组并预处理每张素材的等级键值。
function s.rselect(mg,tp,rg)
	local min,max=1,99
	local lv=rg:GetSum(Card.GetLevel)
	local sg=Group.CreateGroup()
	-- 清空并获取预先通过SetSelectedCard指定的必选卡片组fg。
	local fg=Duel.GrabSelectedCard()
	if #fg>max or #(mg+fg)<min then return nil end
	local lvs,keys={},{}
	-- 为每只待仪式召唤的怪兽tc初始化等级映射表lvs[tc]。
	for tc in aux.Next(rg) do lvs[tc]={} end
	-- 遍历所有可用素材及预选素材，预先构建其对各仪式怪兽的等级特征字符串keys。
	for mc in aux.Next(mg+fg) do
		local parts={}
		-- 遍历目标仪式怪兽组rg，记录素材mc对每只tc提供的仪式等级。
		for tc in aux.Next(rg) do
			local ls=s.rlevels(mc,tc)
			lvs[tc][mc]=ls
			parts[#parts+1]=table.concat(ls,"/")
		end
		keys[mc]=table.concat(parts,",")
	end
	-- 依次将预选必选卡片组fg中的卡片纳入交互选择界面。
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
-- 效果①的处理函数：让玩家从手卡选择1只以上昆虫族仪式怪兽，将双方墓地合计等级以上的昆虫族·龙族素材洗回卡组后进行仪式召唤。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	::cancel::
	-- 获取玩家tp主要怪兽区的可用空位数ft（用于限制同时仪式召唤的怪兽数量）。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	if ft==0 then return end
	-- 获取双方墓地中不受「王家长眠之谷」影响且满足s.mfilter条件的怪兽卡片组。
	local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.mfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,nil)
	-- 获取玩家tp手卡中可用现有墓地素材完成仪式召唤的昆虫族仪式怪兽组tg。
	local tg=Duel.GetMatchingGroup(s.rfilter,tp,LOCATION_HAND,0,nil,e,tp,mg)
	if tg:GetCount()==0 then return end
	-- 发送选择提示消息，提示玩家tp选择要仪式召唤（特殊召唤）的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local sg=tg:SelectSubGroup(tp,s.gcheck,false,1,ft,mg)
	if sg:GetCount()>0 then
		-- 遍历已选仪式怪兽sg，按每只怪兽自身的mat_filter进一步过滤可用素材池mg。
		for tc in aux.Next(sg) do
			if tc.mat_filter then
				mg=mg:Filter(tc.mat_filter,tc,tp)
			else
				mg:RemoveCard(tc)
			end
		end
		-- 发送选择提示消息，提示玩家tp选择要返回卡组的墓地怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		local mat=s.rselect(mg,tp,sg)
		if not mat then goto cancel end
		-- 遍历已选仪式怪兽sg，为每只怪兽绑定所使用的仪式素材mat。
		for tc in aux.Next(sg) do
			tc:SetMaterial(mat)
		end
		-- 为选中的墓地素材mat播放被选为对象的提示动画。
		Duel.HintSelection(mat)
		-- 将素材mat洗回持有者卡组，附带效果、素材及仪式原因标记。
		Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)
		-- 插入时点中断（BreakEffect），使回卡组与后续仪式召唤视为不同时处理。
		Duel.BreakEffect()
		-- 以仪式召唤方式将选中的怪兽sg表侧表示特殊召唤到玩家tp场上。
		Duel.SpecialSummon(sg,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
		-- 遍历完成仪式召唤的怪兽组sg，调用CompleteProcedure()标记其完成正规仪式召唤手续。
		for tc in aux.Next(sg) do
			tc:CompleteProcedure()
		end
	end
end
-- 效果②代价过滤函数：筛选手卡或自己场上表侧表示的昆虫族怪兽且可作为代价送去墓地。
function s.cfilter(c)
	return c:IsFaceupEx() and c:IsRace(RACE_INSECT) and c:IsAbleToGraveAsCost()
end
-- 效果②的发动代价函数：从手卡或己方场上表侧表示怪兽中选1只昆虫族怪兽送去墓地。
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价检查：确认手卡或己方场上存在至少1只满足s.cfilter条件的昆虫族怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil) end
	-- 发送选择提示消息，提示玩家tp选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家tp从手卡或场上表侧表示怪兽中选择1只昆虫族怪兽。
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil)
	-- 将选中的昆虫族怪兽以代价原因（REASON_COST）送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- 效果②的目标函数：检查此卡本身是否可以加入手卡，并登记回手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 向引擎声明本次连锁将把墓地的这张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- 效果②的处理函数：若此卡仍在当前连锁关联中且不受「王家长眠之谷」阻挡，将其加入手卡。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查此卡是否仍与当前连锁保持关联，且在墓地状态下不受王家长眠之谷效果影响。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将此卡以效果原因加入玩家手卡。
		Duel.SendtoHand(e:GetHandler(),nil,REASON_EFFECT)
	end
end
