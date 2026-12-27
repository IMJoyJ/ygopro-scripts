--セリオンズ・イレギュラー
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：以自己墓地最多3只「兽带斗神」怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备卡使用给这张卡装备。
-- ②：从手卡丢弃1张「无尽机关 银星系统」才能发动。对方场上的卡全部破坏。
-- ③：这张卡装备中的场合才能发动。这张卡特殊召唤。那之后，这张卡装备过的怪兽当作装备卡使用给这张卡装备。
function c75290703.initial_effect(c)
	-- ①：以自己墓地最多3只「兽带斗神」怪兽为对象才能发动。这张卡从手卡特殊召唤，作为对象的怪兽当作装备卡使用给这张卡装备。（注意：eqfilter漏写not c:IsForbidden()校验）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(75290703,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,75290703)
	e1:SetTarget(c75290703.sptg1)
	e1:SetOperation(c75290703.spop1)
	c:RegisterEffect(e1)
	-- ②：从手卡丢弃1张「无尽机关 银星系统」才能发动。对方场上的卡全部破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(75290703,1))  --"对方场上的卡全部破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,75290704)
	e2:SetCost(c75290703.descost)
	e2:SetTarget(c75290703.destg)
	e2:SetOperation(c75290703.desop)
	c:RegisterEffect(e2)
	-- ③：这张卡装备中的场合才能发动。这张卡特殊召唤。那之后，这张卡装备过的怪兽当作装备卡使用给这张卡装备。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(75290703,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,75290705)
	e3:SetCondition(c75290703.spcon2)
	e3:SetTarget(c75290703.sptg2)
	e3:SetOperation(c75290703.spop2)
	c:RegisterEffect(e3)
end
-- 过滤自己墓地中满足唯一性检查的「兽带斗神」怪兽。[真实缺陷/YGO382] 缺少not c:IsForbidden()校验，导致被禁止令宣言的怪兽仍可被选为对象并通过Duel.Equip置入场上（违反禁止令裁定fid=14185/14310）。
function c75290703.eqfilter(c,tp)
	return c:IsSetCard(0x179) and c:IsType(TYPE_MONSTER) and c:CheckUniqueOnField(tp)
end
-- ①效果的发动检测与取对象函数：校验对象转移合法性，检查自己怪兽区与魔陷区空位、墓地是否有合法目标及自身能否特召，然后选择最多3只（受魔陷区空位限制）墓地「兽带斗神」怪兽为对象。
function c75290703.sptg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c75290703.eqfilter(chkc,tp) and chkc:IsControler(tp) end
	-- 获取自己魔法与陷阱区域当前的可用空位数。
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	-- 发动合法性检查：确认自己怪兽区与魔陷区均至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and ft>0
		-- 并且确认自己墓地至少存在1只可作为对象的「兽带斗神」怪兽。
		and Duel.IsExistingTarget(c75290703.eqfilter,tp,LOCATION_GRAVE,0,1,nil,tp)
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	if ft>3 then ft=3 end
	-- 向发动方显示提示信息“请选择要装备的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让发动方从自己墓地选择1至ft（最多3）只满足eqfilter的「兽带斗神」怪兽作为对象。
	local sg=Duel.SelectTarget(tp,c75290703.eqfilter,tp,LOCATION_GRAVE,0,1,ft,nil,tp)
	-- 设置操作信息：预计有#sg张卡离开墓地。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,sg,#sg,0,0)
	-- 设置操作信息：预计将手卡的这张卡特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：将自身从手卡特殊召唤后，将仍与效果关联的对象怪兽（受魔陷区空位限制）当作装备卡使用装备给自身并赋予装备限制效果。
function c75290703.spop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再次确认自己怪兽区有空位且自身仍与效果关联。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsRelateToEffect(e)
		-- 将自身以表侧表示从手卡特殊召唤到自己场上，并确认特召成功。
		and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取本次连锁的所有对象卡并过滤出仍与效果关联的卡。
		local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
		-- 重新获取自己魔法与陷阱区域当前的可用空位数。
		local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
		if ft<=0 then return end
		if g:GetCount()>ft then
			-- 若对象数量超过当前可用魔陷区空位，则提示发动方选择要装备的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
			g=g:Select(tp,ft,ft,nil)
		end
		if g:GetCount()>0 then
			local tc=g:GetFirst()
			while tc do
				-- 将对象怪兽tc当作装备卡使用装备给自身c（is_step=true分步装备，后续需调用Duel.EquipComplete）。[真实缺陷/YGO382] 经ocgcore源码operations.cpp field::equip核实，引擎底层与CheckEquipTarget均不检查STATUS_FORBIDDEN，因eqfilter缺少not c:IsForbidden()校验，受禁止令宣言的墓地怪兽会被非法作为装备卡置入场上，违背禁止令裁定fid=14185/14310。
				Duel.Equip(tp,tc,c,true,true)
				-- 为装备卡tc注册装备限制效果，限定其只能装备给这张卡（Owner）。
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
				e1:SetCode(EFFECT_EQUIP_LIMIT)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				e1:SetValue(c75290703.eqlimit)
				tc:RegisterEffect(e1)
				tc=g:GetNext()
			end
			-- 完成所有分步装备操作，统一触发相关时点。
			Duel.EquipComplete()
		end
	end
end
-- 装备限制判定函数：仅当被装备怪兽c就是此效果的持有者（Owner）时返回true。
function c75290703.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 过滤手卡中可以丢弃的「无尽机关 银星系统」（21887075）。
function c75290703.cfilter(c)
	return c:IsCode(21887075) and c:IsDiscardable()
end
-- ②效果的代价函数：检查手卡是否有可丢弃的「无尽机关 银星系统」并将其丢弃。
function c75290703.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价合法性检查：确认手卡至少有1张满足cfilter的「无尽机关 银星系统」。
	if chk==0 then return Duel.IsExistingMatchingCard(c75290703.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 让发动方从手卡丢弃1张「无尽机关 银星系统」作为发动代价。
	Duel.DiscardHand(tp,c75290703.cfilter,1,1,REASON_COST+REASON_DISCARD)
end
-- ②效果的发动检测函数：检查对方场上是否存在至少1张卡，提示对方并设置破坏全部对方场上卡的操作信息。
function c75290703.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认对方场上至少存在1张卡。
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向对方玩家提示发动方选择了②效果。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 获取对方场上的全部卡片组。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	-- 设置操作信息：预计破坏对方场上的全部卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ②效果的处理函数：获取对方场上的全部卡并全部破坏。
function c75290703.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取对方场上的全部卡片组。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	-- 以效果破坏对方场上的全部卡。
	Duel.Destroy(g,REASON_EFFECT)
end
-- ③效果的发动条件函数：确认这张卡目前正处于作为装备卡装备着的状态（存在装备对象）。
function c75290703.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetEquipTarget()
end
-- ③效果的发动检测函数：检查自己怪兽区是否有空位且这张卡能否从魔陷区特殊召唤，并设置特召操作信息。
function c75290703.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认自己怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计将这张卡特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ③效果的处理函数：记录当前装备对象tc，特殊召唤自身成功后中断效果，将tc当作装备卡装备给自身并赋予装备限制效果。
function c75290703.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetEquipTarget()
	-- 确认自身仍与效果关联、成功特殊召唤到自己场上，且此前记录的装备对象tc存在。
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 and tc then
		-- 中断当前效果处理，使自身特殊召唤与重新装备tc视为不同时处理。
		Duel.BreakEffect()
		-- 将之前装备过的怪兽tc当作装备卡使用装备给自身c（保持其原表示形式参数up=false）。
		Duel.Equip(tp,tc,c,false)
		-- 为被当作装备卡的tc注册装备限制效果，限定其只能装备给这张卡（Owner）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c75290703.eqlimit)
		tc:RegisterEffect(e1)
	end
end
