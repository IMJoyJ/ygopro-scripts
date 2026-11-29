--カオス・バリアンズ・チェンジ
local s,id,o=GetID()
-- 注册这张卡的①升阶/降阶超量召唤效果以及②墓地回收抽卡效果
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：以自己场上1只「假面魔蹈士」超量怪兽为对象才能发动。比那只自己怪兽阶级高1阶或低2阶的1只「No.」超量怪兽在作为对象的怪兽上面重叠当作超量召唤从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，从自己墓地以「阴影」怪兽或「假面魔蹈士」超量怪兽合计3只为对象才能发动。那些怪兽用喜欢的顺序回到卡组最下面。那之后，自己抽1张。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	-- 设置②效果的代价为把墓地的这张卡除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.drtg)
	e2:SetOperation(s.drop)
	c:RegisterEffect(e2)
end
-- 过滤自己场上表侧表示、可作为超量素材且额外卡组存在对应可叠放「No.」超量怪兽的「假面魔蹈士」超量怪兽
function s.filter1(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0x1e3) and c:IsType(TYPE_XYZ)
		-- 检查是否存在必须成为超量素材的限制效果冲突
		and aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_XMATERIAL)
		-- 检查额外卡组是否存在比该怪兽阶级高1或低2的可超量召唤「No.」怪兽
		and Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,c,c:GetRank())
end
-- 过滤阶级为目标阶级+1或-2、可叠放且有额外怪兽区空位可超量召唤的「No.」超量怪兽
function s.filter2(c,e,tp,mc,rk)
	return c:IsRank(rk+1,rk-2) and c:IsSetCard(0x48) and c:IsType(TYPE_XYZ) and mc:IsCanBeXyzMaterial(c)
		-- 检查该超量怪兽能否以超量召唤方式特殊召唤且目标怪兽离场后有可用额外怪兽区空位
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- ①效果的Target函数：验证对象合法性，选择场上1只「假面魔蹈士」超量怪兽为对象并登记特召操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.filter1(chkc,e,tp) end
	-- 检查自己怪兽区是否存在至少1只满足条件的「假面魔蹈士」超量怪兽
	if chk==0 then return Duel.IsExistingTarget(s.filter1,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向控制者发送“请选择效果的对象”的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从自己怪兽区选择1只满足条件的超量怪兽作为对象
	Duel.SelectTarget(tp,s.filter1,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 登记从自己额外卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果的Operation函数：校验对象怪兽状态后从额外卡组选1只符合条件的「No.」超量怪兽重叠特召
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次效果选定的对象超量怪兽
	local tc=Duel.GetFirstTarget()
	-- 再次检查对象怪兽是否满足必须作为超量素材的限制条件
	if not aux.MustMaterialCheck(tc,tp,EFFECT_MUST_BE_XMATERIAL)
		or tc:IsFacedown() or not tc:IsRelateToChain() or tc:IsControler(1-tp) or tc:IsImmuneToEffect(e) then return end
	-- 向控制者发送“请选择要特殊召唤的卡”的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己额外卡组选择1只阶级高1或低2的「No.」超量怪兽
	local g=Duel.SelectMatchingCard(tp,s.filter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,tc,tc:GetRank())
	local sc=g:GetFirst()
	if sc then
		local mg=tc:GetOverlayGroup()
		if mg:GetCount()~=0 then
			-- 将对象怪兽原本持有的超量素材转移到新超量怪兽下方
			Duel.Overlay(sc,mg)
		end
		sc:SetMaterial(Group.FromCards(tc))
		-- 将对象怪兽自身叠放到新超量怪兽下方作为超量素材
		Duel.Overlay(sc,Group.FromCards(tc))
		-- 将所选「No.」超量怪兽以超量召唤方式表侧表示特殊召唤
		Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)
		sc:CompleteProcedure()
	end
end
-- 过滤可返回卡组的「阴影」怪兽或「假面魔蹈士」超量怪兽
function s.tdfilter(c)
	return (c:IsSetCard(0x87) or c:IsSetCard(0x1e3) and c:IsType(TYPE_XYZ)) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
end
-- ②效果的Target函数：验证对象合法性，检查能否抽卡并从墓地选择3只目标怪兽
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.tdfilter(chkc) end
	-- 检查控制者当前是否允许抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1)
		-- 检查自己墓地是否存在至少3只满足条件的目标怪兽
		and Duel.IsExistingTarget(s.tdfilter,tp,LOCATION_GRAVE,0,3,nil) end
	-- 向控制者发送“请选择要返回卡组的卡”的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家从自己墓地选择3只满足条件的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.tdfilter,tp,LOCATION_GRAVE,0,3,3,nil)
	-- 登记将选中的3张对象卡返回卡组（或额外卡组）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),0,0)
	-- 登记控制者抽1张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果的Operation函数：把仍与连锁相关的对象怪兽按自选顺序放回卡组最下面，若有卡回到卡组·额外卡组则抽1张卡
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取所有仍与当前连锁相关的对象卡片组
	local sg=Duel.GetTargetsRelateToChain()
	if #sg==0 then return end
	-- 让控制者将对象怪兽按喜欢的顺序放回卡组最下面（超量怪兽则回额外卡组）
	aux.PlaceCardsOnDeckBottom(tp,sg)
	-- 获取实际被放回卡组或额外卡组的卡片组
	local g=Duel.GetOperatedGroup()
	local ct=g:FilterCount(Card.IsLocation,nil,LOCATION_DECK+LOCATION_EXTRA)
	if ct>0 then
		-- 中断当前效果处理，使放回卡组与之后的抽卡视为不同时处理
		Duel.BreakEffect()
		-- 让控制者以效果抽1张卡
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
