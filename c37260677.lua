--竜王絶火ゾロア
-- 效果：
-- 「大贤者」怪兽＋融合·同调·超量·连接怪兽
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己墓地或对方场上1只效果怪兽为对象才能发动。那只效果怪兽当作装备魔法卡使用给这张卡装备。
-- ②：怪兽的效果发动时，把自己场上1张表侧表示的「大贤者」怪兽卡送去墓地才能发动。那个效果无效。那之后，可以把对方场上1张卡破坏。
local s,id,o=GetID()
-- 初始化「龙王绝火 琐罗亚」的卡片效果，启用复苏限制、注册融合素材手续，并注册①的装备起动效果e1和②的无效怪兽效果/可选破坏诱发即时效果e2
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设定融合召唤条件：「大贤者」怪兽＋融合·同调·超量·连接怪兽
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x150),s.mfilter,true)
	-- ①：以自己墓地或对方场上1只效果怪兽为对象才能发动。那只效果怪兽当作装备魔法卡使用给这张卡装备。（这个卡名的①的效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"装备"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)
	-- ②：怪兽的效果发动时，把自己场上1张表侧表示的「大贤者」怪兽卡送去墓地才能发动。那个效果无效。那之后，可以把对方场上1张卡破坏。（这个卡名的②的效果1回合只能使用1次）（注：YGO402警告——本效果e2仅设置了CATEGORY_DISABLE而未包含CATEGORY_DESTROY，详见id 37说明）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"效果无效"
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.discon)
	e2:SetCost(s.discost)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
end
s.material_type=TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK
-- 辅助检查函数：判断作为融合素材的2张卡是否分别为「大贤者」卡和同调怪兽
function s.synchro_fusion_check(tp,sg,fc)
	-- 调用aux.gffcheck检查素材组中是否分别满足IsFusionSetCard(0x150)与IsFusionType(TYPE_SYNCHRO)
	return aux.gffcheck(sg,Card.IsFusionSetCard,0x150,Card.IsFusionType,TYPE_SYNCHRO)
end
-- 融合素材2的筛选函数：检查卡片作为融合素材时是否属于融合·同调·超量·连接怪兽
function s.mfilter(c)
	return c:IsFusionType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK)
end
-- ①效果的装备对象筛选函数：表侧表示（墓地亦视为表侧）的效果怪兽、未被禁止且通过场上唯一性检查，并且是自己墓地的卡或对方场上可变更控制权的怪兽
function s.eqfilter(c,tp)
	return c:IsFaceupEx() and c:IsAllTypes(TYPE_EFFECT+TYPE_MONSTER) and not c:IsForbidden() and c:CheckUniqueOnField(tp)
		and (c:IsLocation(LOCATION_GRAVE) and c:IsControler(tp)
		or c:IsLocation(LOCATION_MZONE) and c:IsControler(1-tp) and c:IsAbleToChangeControler())
end
-- e1的目标处理函数：检查魔法与陷阱区域有空位且存在合法的装备对象，优先从场上选择目标并设置离开墓地信息
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_ONFIELD) and s.eqfilter(chkc,tp) end
	-- 检查自己魔法与陷阱区域是否有至少1个可用空格用于放置装备卡
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己墓地或对方场上是否存在至少1只满足s.eqfilter的对象怪兽
		and Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_GRAVE,LOCATION_ONFIELD,1,nil,tp) end
	-- 设置选择提示信息为“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 优先从对方场上、其次从自己墓地选择1只符合条件的怪兽作为效果对象
	local g=aux.SelectTargetFromFieldFirst(tp,s.eqfilter,tp,LOCATION_GRAVE,LOCATION_ONFIELD,1,1,nil,tp)
	if g:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)>0 then
		-- 若所选对象位于墓地，则登记CATEGORY_LEAVE_GRAVE操作信息
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
	end
end
-- e1的效果处理函数：若对象仍与效果联系、不受王家长眠之谷阻挡且仍为表侧效果怪兽，则将其作为装备魔法卡装备给这张卡并赋予装备限制效果
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取e1发动时所选的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 确认对象仍与效果有联系、可通过王家长眠之谷检查，且仍为表侧表示的效果怪兽
	if tc:IsRelateToEffect(e) and aux.NecroValleyFilter()(tc) and tc:IsFaceupEx() and tc:IsAllTypes(TYPE_EFFECT+TYPE_MONSTER) then
		local c=e:GetHandler()
		-- 将对象怪兽当作自己魔法与陷阱区域的装备卡装备给这张卡，失败则结束处理
		if not Duel.Equip(tp,tc,c,false) then return end
		-- 那只效果怪兽当作装备魔法卡使用给这张卡装备。（赋予仅能装备给本卡的装备限制效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(s.eqlimit)
		tc:RegisterEffect(e1)
	end
end
-- 装备限制判定函数：只有这张卡的拥有者（即「龙王绝火 琐罗亚」自身）才能被装备
function s.eqlimit(e,c)
	return e:GetOwner()==c
end
-- e2的发动条件：所连锁发动的必须是怪兽的效果
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	return re:IsActiveType(TYPE_MONSTER)
end
-- e2的代价筛选函数：自己场上表侧表示、属于「大贤者」字段、原本种类为怪兽且可作为代价送去墓地的卡（含当作魔法卡存在的怪兽卡）
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x150)
		and bit.band(c:GetOriginalType(),TYPE_MONSTER)~=0 and c:IsAbleToGraveAsCost()
end
-- e2的发动代价函数：检查并将自己场上1张表侧表示的「大贤者」怪兽卡送去墓地
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在至少1张符合条件的「大贤者」怪兽卡作为发动代价
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 设置选择提示信息为“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己场上选择1张表侧表示的「大贤者」怪兽卡
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 将选择的卡作为发动代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- e2的目标处理函数：确认可发动并登记将触发连锁的怪兽效果无效的操作信息
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记操作信息：将连锁触发的1张卡的效果无效
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- e2的效果处理函数：将连锁中的怪兽效果无效，若成功且对方场上有卡，可选择是否中断处理后破坏对方场上1张卡
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 执行效果无效并检查是否成功，且对方场上至少存在1张卡
	if Duel.NegateEffect(ev) and Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil)
		-- 询问玩家是否要将对方场上1张卡破坏
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否把卡破坏？"
		-- 中断当前效果处理，使后续破坏与无效视为不同时处理
		Duel.BreakEffect()
		-- 设置选择提示信息为“请选择要破坏的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让玩家从对方场上选择1张卡（不取对象）
		local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
		if g:GetCount()>0 then
			-- 手动播放所选卡片的选定高亮动画
			Duel.HintSelection(g)
			-- 破坏对方场上那1张卡（注：YGO402警告——发动型效果e2的SetCategory仅写了CATEGORY_DISABLE，未包含CATEGORY_DESTROY，且distg未登记CATEGORY_DESTROY的OperationInfo；因破坏属于无效成功后的可选后续处理，不必然破坏，部分脚本会省略CATEGORY_DESTROY，但若存在需要检测CATEGORY_DESTROY的外部效果则无法识别）
			Duel.Destroy(g,REASON_EFFECT)
		end
	end
end
