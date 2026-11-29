--コダイダロス
local s,id,o=GetID()
-- 初始化卡片效果，注册卡名记述、卡名变更、1回合1次特殊召唤限制、苏生限制，以及连接召唤手续和①②效果
function s.initial_effect(c)
	-- 记录这张卡记述了「龙都 亚特兰蒂斯」和「海」的卡名
	aux.AddCodeList(c,38391684,22702055)
	-- 使这张卡只要在怪兽区域表侧表示存在，卡名就当作「海」使用
	aux.EnableChangeCode(c,22702055)
	c:SetSPSummonOnce(id)
	c:EnableReviveLimit()
	-- 连接召唤条件：水属性怪兽2只（受「龙都 亚特兰蒂斯」效果影响的场合连接素材数和连接数值减少1，可用1只水属性怪兽连接召唤）。自己对这张卡名1回合只能有1次特殊召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,3))
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCondition(s.LinkCondition(s.mfilter,1,2,s.glcheck))
	e0:SetTarget(s.LinkTarget(s.mfilter,1,2,s.glcheck))
	e0:SetOperation(s.LinkOperation(s.mfilter,1,2,s.glcheck))
	e0:SetValue(SUMMON_TYPE_LINK)
	c:RegisterEffect(e0)
	-- ①：这张卡连接召唤的场合才能发动。这个回合的结束阶段，从自己墓地把这张卡名以外的1张有「龙都 亚特兰蒂斯」的卡名记述的卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(s.thcon)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，把自己场上1张表侧表示的「海」送去墓地才能发动。选场上1～2张魔法·陷阱卡送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCost(s.tgcost)
	e2:SetTarget(s.tgtg)
	e2:SetOperation(s.tgop)
	c:RegisterEffect(e2)
end
-- 连接素材过滤函数，限定素材必须是水属性怪兽
function s.mfilter(c)
	return c:IsLinkAttribute(ATTRIBUTE_WATER)
end
-- 连接素材组检查函数，判断是否受「龙都 亚特兰蒂斯」效果影响或所选素材数量恰好为2只
function s.glcheck(g,c,tp)
	-- 检查玩家tp是否受到「龙都 亚特兰蒂斯」的减素材效果影响，或者所选素材组数量为2只
	return Duel.IsPlayerAffectedByEffect(tp,38391684) or g:GetCount()==2
end
-- 连接素材基础过滤函数，检查卡片是否表侧表示（或允许里侧/不在场上）、能否作为连接素材且符合指定素材条件f
function s.LConditionFilter(c,f,lc,e)
	return (c:IsFaceup() or not c:IsOnField() or e:IsHasProperty(EFFECT_FLAG_SET_AVAILABLE))
		and c:IsCanBeLinkMaterial(lc) and (not f or f(c))
end
-- 额外连接素材过滤函数，检查手卡·魔陷区或对方场上是否有具有EFFECT_EXTRA_LINK_MATERIAL效果且符合条件的卡
function s.LExtraFilter(c,f,lc,tp)
	if c:IsOnField() and c:IsFacedown() then return false end
	if not c:IsCanBeLinkMaterial(lc) or f and not f(c) then return false end
	local le={c:IsHasEffect(EFFECT_EXTRA_LINK_MATERIAL,tp)}
	for _,te in pairs(le) do
		local tf=te:GetValue()
		local related,valid=tf(te,lc,nil,c,tp)
		if related then return true end
	end
	return false
end
-- 计算连接素材的连接数值，连接标记大于1的连接怪兽提供1或自身连接数的数值，其余怪兽提供1
function s.GetLinkCount(c)
	if c:IsLinkType(TYPE_LINK) and c:GetLink()>1 then
		return 1+0x10000*c:GetLink()
	else return 1 end
end
-- 收集当前可用作连接召唤素材的所有卡片组（自己怪兽区以及额外的手卡·魔陷区·对方场上素材）
function s.GetLinkMaterials(tp,f,lc,e)
	-- 获取自己怪兽区域中符合连接素材条件的怪兽组
	local mg=Duel.GetMatchingGroup(s.LConditionFilter,tp,LOCATION_MZONE,0,nil,f,lc,e)
	-- 获取自己手卡·魔陷区及对方场上可通过额外连接素材效果使用的卡片组
	local mg2=Duel.GetMatchingGroup(s.LExtraFilter,tp,LOCATION_HAND+LOCATION_SZONE,LOCATION_ONFIELD,nil,f,lc,tp)
	if mg2:GetCount()>0 then mg:Merge(mg2) end
	return mg
end
-- 检查单张卡在当前素材组mg中是否满足其自身的额外连接素材限制条件
function s.LCheckOtherMaterial(c,mg,lc,tp)
	local le={c:IsHasEffect(EFFECT_EXTRA_LINK_MATERIAL,tp)}
	local res1=false
	local res2=true
	for _,te in pairs(le) do
		local f=te:GetValue()
		local related,valid=f(te,lc,mg,c,tp)
		if related then res2=false end
		if related and valid then res1=true end
	end
	return res1 or res2
end
-- 检查素材组sg中是否存在与其余已选素材不兼容的额外连接素材卡
function s.LUncompatibilityFilter(c,sg,lc,tp)
	-- 从已选素材组sg中排除当前卡片c，得到其余素材组
	local mg=sg:Filter(aux.TRUE,c)
	return not s.LCheckOtherMaterial(c,mg,lc,tp)
end
-- 验证已选连接素材组sg是否满足连接数值合计、额外怪兽区空位、全局条件gf、素材兼容性及必选素材lmat要求
function s.LCheckGoal(sg,tp,lc,gf,lmat)
	-- 判断玩家是否受「龙都 亚特兰蒂斯」效果影响，进而决定按连接数1还是连接怪兽自身连接数核算素材合计
	return (Duel.IsPlayerAffectedByEffect(tp,38391684)
		and sg:CheckWithSumEqual(s.GetLinkCount,1,#sg,#sg)
		or sg:CheckWithSumEqual(s.GetLinkCount,lc:GetLink(),#sg,#sg))
		-- 检查素材离场后从额外卡组特殊召唤的空位是否足够，且满足自定义素材组条件gf
		and Duel.GetLocationCountFromEx(tp,tp,sg,lc)>0 and (not gf or gf(sg,lc,tp))
		and not sg:IsExists(s.LUncompatibilityFilter,1,nil,sg,lc,tp)
		and (not lmat or sg:IsContains(lmat))
end
-- 消耗所选连接素材中具有额外连接素材效果的卡片的使用次数限制
function s.LExtraMaterialCount(mg,lc,tp)
	-- 遍历最终选定的每一张连接素材卡
	for tc in aux.Next(mg) do
		local le={tc:IsHasEffect(EFFECT_EXTRA_LINK_MATERIAL,tp)}
		for _,te in pairs(le) do
			-- 获取除当前遍历卡tc之外的其他已选素材卡组
			local sg=mg:Filter(aux.TRUE,tc)
			local f=te:GetValue()
			local related,valid=f(te,lc,sg,tc,tp)
			if related and valid then
				te:UseCountLimit(tp)
			end
		end
	end
end
-- 生成自定义连接召唤的条件函数，检查是否满足连接召唤条件及是否存在合法的连接素材组合
function s.LinkCondition(f,minct,maxct,gf)
	return  function(e,c,og,lmat,min,max)
				if c==nil then return true end
				if c:IsType(TYPE_PENDULUM) and c:IsFaceup() then return false end
				local minc=minct
				local maxc=maxct
				if min then
					if min>minc then minc=min end
					if max<maxc then maxc=max end
					if minc>maxc then return false end
				end
				local tp=c:GetControler()
				local mg=nil
				if og then
					mg=og:Filter(s.LConditionFilter,nil,f,c,e)
				else
					mg=s.GetLinkMaterials(tp,f,c,e)
				end
				if lmat~=nil then
					if not s.LConditionFilter(lmat,f,c,e) then return false end
					mg:AddCard(lmat)
				end
				-- 获取玩家tp当前必须作为连接素材使用的卡片组
				local fg=Duel.GetMustMaterial(tp,EFFECT_MUST_BE_LMATERIAL)
				-- 若存在必选连接素材但不在可用素材组mg中，则返回false表示无法满足召唤条件
				if fg:IsExists(aux.MustMaterialCounterFilter,1,nil,mg) then return false end
				-- 将必选连接素材预先设为已选择状态以参与子集检查
				Duel.SetSelectedCard(fg)
				return mg:CheckSubGroup(s.LCheckGoal,minc,maxc,tp,c,gf,lmat)
			end
end
-- 生成自定义连接召唤的目标选择函数，引导玩家选择连接素材并保存到效果的LabelObject中
function s.LinkTarget(f,minct,maxct,gf)
	return  function(e,tp,eg,ep,ev,re,r,rp,chk,c,og,lmat,min,max)
				local minc=minct
				local maxc=maxct
				if min then
					if min>minc then minc=min end
					if max<maxc then maxc=max end
					if minc>maxc then return false end
				end
				local mg=nil
				if og then
					mg=og:Filter(s.LConditionFilter,nil,f,c,e)
				else
					mg=s.GetLinkMaterials(tp,f,c,e)
				end
				if lmat~=nil then
					if not s.LConditionFilter(lmat,f,c,e) then return false end
					mg:AddCard(lmat)
				end
				-- 获取玩家tp当前必须作为连接素材使用的卡片组
				local fg=Duel.GetMustMaterial(tp,EFFECT_MUST_BE_LMATERIAL)
				-- 将必选连接素材设为预先已选择的卡片
				Duel.SetSelectedCard(fg)
				-- 提示玩家tp选择要作为连接素材的卡
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_LMATERIAL)  --"请选择要作为连接素材的卡"
				-- 检查当前连接召唤操作是否允许取消回滚
				local cancel=Duel.IsSummonCancelable()
				local sg=mg:SelectSubGroup(tp,s.LCheckGoal,cancel,minc,maxc,tp,c,gf,lmat)
				if sg then
					sg:KeepAlive()
					e:SetLabelObject(sg)
					return true
				else return false end
			end
end
-- 生成自定义连接召唤的处理函数，设置连接素材、消耗额外素材次数并将素材送去墓地
function s.LinkOperation(f,minct,maxct,gf)
	return  function(e,tp,eg,ep,ev,re,r,rp,c,og,lmat,min,max)
				local g=e:GetLabelObject()
				c:SetMaterial(g)
				s.LExtraMaterialCount(g,c,tp)
				-- 将选定的连接素材组g以作为连接素材的原因送去墓地
				Duel.SendtoGrave(g,REASON_MATERIAL+REASON_LINK)
				g:DeleteGroup()
			end
end
-- ①效果发动条件函数，判断这张卡是否是通过连接召唤特殊召唤成功的
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- ①效果处理函数，注册一个在当前回合结束阶段自动执行的墓地检索延迟效果
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合的结束阶段，从自己墓地把这张卡名以外的1张有「龙都 亚特兰蒂斯」的卡名记述的卡加入手卡。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetOperation(s.thop2)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为玩家tp注册在结束阶段生效的延迟连续效果e1
	Duel.RegisterEffect(e1,tp)
end
-- ①效果回收过滤函数，筛选非这张卡名、文本记述了「龙都 亚特兰蒂斯」且可以加入手卡的卡
function s.thfilter(c)
	-- 检查卡片不是当前卡号id、记述了「龙都 亚特兰蒂斯」（38391684）且能够加入手卡
	return not c:IsCode(id) and aux.IsCodeListed(c,38391684) and c:IsAbleToHand()
end
-- 结束阶段延迟效果的实际处理函数，提示卡图后从自己墓地选1张满足条件的卡加入手卡并展示
function s.thop2(e,tp,eg,ep,ev,re,r,rp)
	-- 播放这张卡的卡图提示动画，表明延迟效果开始处理
	Duel.Hint(HINT_CARD,0,id)
	-- 提示玩家tp选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己墓地选择1张不受王家长眠之谷影响且满足回收条件的卡
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		-- 以效果原因将选中的卡加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ②效果代价过滤函数，筛选自己场上表侧表示、能作为代价送去墓地的「海」，且送墓后场上仍存在至少1张魔陷卡
function s.cfilter(c,tp)
	return c:IsFaceup() and c:IsCode(22702055) and c:IsAbleToGraveAsCost()
		-- 确认将该卡c排除后，双方场上依然存在至少1张可作为效果对象的魔法·陷阱卡
		and Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c)
end
-- ②效果代价函数，检测并选择自己场上1张表侧表示的「海」作为发动代价送去墓地
function s.tgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在满足代价条件的卡（同时确保发动后有可送墓的目标）
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil,tp) end
	-- 提示玩家tp选择要作为代价送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己场上选择1张满足条件的表侧表示「海」
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_ONFIELD,0,1,1,nil,tp)
	-- 将选中的「海」以支付代价的原因送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- ②效果目标过滤函数，筛选场上可以送去墓地的魔法·陷阱卡
function s.tgfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGrave()
end
-- ②效果对象检查与操作信息设置函数，确认场上存在魔陷卡并登记送墓操作信息
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方场上是否存在至少1张可送去墓地的魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向引擎登记此次连锁包含把场上至少1张卡送去墓地的效果信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_ONFIELD)
end
-- ②效果处理函数，从双方场上选1～2张魔法·陷阱卡送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家tp选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从双方场上选择1至2张可送去墓地的魔法·陷阱卡
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,2,nil)
	if g:GetCount()>0 then
		-- 为选中的魔法·陷阱卡组g显示选定提示动画
		Duel.HintSelection(g)
		-- 以效果原因将选中的魔法·陷阱卡送去墓地
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
