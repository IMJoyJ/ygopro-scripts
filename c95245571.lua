--肆世壊の双牙
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：把自己场上1只「恐吓爪牙族」怪兽解放，以对方场上2张卡为对象才能发动。那些卡破坏。自己场上有「维萨斯-斯塔弗罗斯特」存在的场合，这个效果破坏的卡不去墓地而除外。
-- ②：场上有连接3以上的怪兽存在的场合，把墓地的这张卡除外才能发动。这个回合，场上的连接怪兽不能把效果发动。
function c95245571.initial_effect(c)
	-- 在卡片上记录关联卡号56099748（「维萨斯-斯塔弗罗斯特」），供检索相关字段效果识别。
	aux.AddCodeList(c,56099748)
	-- 这个卡名的卡在1回合只能发动1张。①：把自己场上1只「恐吓爪牙族」怪兽解放，以对方场上2张卡为对象才能发动。那些卡破坏。自己场上有「维萨斯-斯塔弗罗斯特」存在的场合，这个效果破坏的卡不去墓地而除外。【真实缺陷·YGO304】target函数第52行的if chkc分支漏写了chkc:IsControler(1-tp)，与卡文及同函数单侧选对象矛盾。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(95245571,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,95245571+EFFECT_COUNT_CODE_OATH)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(c95245571.cost)
	e1:SetTarget(c95245571.target)
	e1:SetOperation(c95245571.activate)
	c:RegisterEffect(e1)
	-- ②：场上有连接3以上的怪兽存在的场合，把墓地的这张卡除外才能发动。这个回合，场上的连接怪兽不能把效果发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(95245571,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMING_DRAW_PHASE)
	e2:SetCondition(c95245571.cacon)
	-- 设置②效果的发动代价为将墓地中的这张卡除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c95245571.catg)
	e2:SetOperation(c95245571.caop)
	c:RegisterEffect(e2)
end
-- ①效果的代价预处理函数：在e:SetLabel(1)中做标记，以便在target函数里同步校验“解放代价后对方场上是否仍有2张可破坏对象”。
function c95245571.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(1)
	return true
end
-- 定义「维萨斯-斯塔弗罗斯特」存在判定过滤函数：表侧表示且卡名为56099748。
function c95245571.actfilter(c)
	return c:IsCode(56099748) and c:IsFaceup()
end
-- 定义破坏目标过滤函数：若无「维萨斯-斯塔弗罗斯特」（check为true）则不额外限制，否则目标卡必须能够被除外。
function c95245571.desfilter(c,check)
	return check or c:IsAbleToRemove()
end
-- 定义配合解放代价的破坏目标过滤函数：满足desfilter条件，且不能是正在被考虑解放怪兽的装备卡，也不能是这张陷阱卡自身。
function c95245571.descfilter(c,tc,ec,check)
	return c95245571.desfilter(c,check) and c:GetEquipTarget()~=tc and c~=ec
end
-- 定义解放代价怪兽过滤函数：须为「恐吓爪牙族」怪兽，且假设其被解放后对方场上仍存在至少2张满足descfilter条件的可取对象卡。
function c95245571.costfilter(c,ec,tp,check)
	if not c:IsSetCard(0x17a) then return false end
	-- 检查对方场上（tp,0,LOCATION_ONFIELD）是否存在至少2张可成为效果对象并满足descfilter条件的卡。
	return Duel.IsExistingTarget(c95245571.descfilter,tp,0,LOCATION_ONFIELD,2,c,c,ec,check)
end
-- ①效果的发动时处理函数：根据场上是否有「维萨斯-斯塔弗罗斯特」决定目标筛选条件，校验并执行解放代价，最后选取对方场上2张卡作为破坏对象并登记操作信息。
function c95245571.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- 判断是否不存在表侧表示的「维萨斯-斯塔弗罗斯特」；若不存在则check为true，目标无需校验能否被除外。
	local check=not Duel.IsExistingMatchingCard(c95245571.actfilter,tp,LOCATION_ONFIELD,0,1,nil)
	-- 【真实缺陷·YGO304】对象转移校验分支if chkc then只检查了chkc:IsOnField() and chkc~=c and c95245571.desfilter(chkc,check)，漏掉了单侧控制者限定chkc:IsControler(1-tp)；这与卡文「以对方场上2张卡为对象」以及同函数内tp,0,LOCATION_ONFIELD的单侧Duel.IsExistingTarget/Duel.SelectTarget矛盾，会导致对象转移效果错误地把对象转移到自己场上的卡。正确做法是补上and chkc:IsControler(1-tp)。
	if chkc then return chkc:IsOnField() and chkc~=c and c95245571.desfilter(chkc,check) end
	if chk==0 then
		if e:GetLabel()==1 then
			e:SetLabel(0)
			-- 在chk==0且经过cost标记（Label==1）时，检查自己场上是否存在可解放的「恐吓爪牙族」怪兽且解放后对方场上仍有2张合法对象。
			return Duel.CheckReleaseGroup(tp,c95245571.costfilter,1,c,c,tp,check)
		else
			-- 在非cost预处理路径的chk==0检查中，直接判断对方场上是否存在至少2张满足desfilter条件的可取对象卡。
			return Duel.IsExistingTarget(c95245571.desfilter,tp,0,LOCATION_ONFIELD,2,c,check)
		end
	end
	if e:GetLabel()==1 then
		e:SetLabel(0)
		-- 若e:GetLabel()==1，则让玩家从自己场上选择1只满足costfilter条件的「恐吓爪牙族」怪兽作为解放代价。
		local sg=Duel.SelectReleaseGroup(tp,c95245571.costfilter,1,1,c,c,tp,check)
		-- 将选中的「恐吓爪牙族」怪兽作为代价（REASON_COST）解放。
		Duel.Release(sg,REASON_COST)
	end
	-- 向发动玩家发送选择提示信息：“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从对方场上选择2张满足desfilter条件的卡作为破坏对象。
	local g=Duel.SelectTarget(tp,c95245571.desfilter,tp,0,LOCATION_ONFIELD,2,2,c,check)
	-- 向连锁登记操作信息：预计破坏所选定的2张对象卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,2,0,0)
end
-- ①效果的处理函数：获取仍与当前效果相关联的对象卡；若自己场上有表侧表示的「维萨斯-斯塔弗罗斯特」则破坏并除外，否则通常效果破坏。
function c95245571.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取①效果在发动时所选取的2张对象卡。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=g:Filter(Card.IsRelateToEffect,nil,e)
	-- 判断自己场上是否存在表侧表示的「维萨斯-斯塔弗罗斯特」。
	if Duel.IsExistingMatchingCard(c95245571.actfilter,tp,LOCATION_ONFIELD,0,1,nil) then
		-- 将仍相关联的对象卡以效果破坏，不去墓地而是直接除外（LOCATION_REMOVED）。
		Duel.Destroy(sg,REASON_EFFECT,LOCATION_REMOVED)
	else
		-- 将仍相关联的对象卡以效果通常破坏送去墓地。
		Duel.Destroy(sg,REASON_EFFECT)
	end
end
-- ②效果的发动条件：检查双方怪兽区是否存在至少1只连接3以上的连接怪兽。
function c95245571.cacon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断双方场上怪兽区是否存在连接值大于等于3的怪兽。
	return Duel.IsExistingMatchingCard(Card.IsLinkAbove,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,3)
end
-- ②效果的发动前检查：确认当前玩家本回合尚未叠加该卡的封锁标识（防止无意义重复发动）。
function c95245571.catg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家tp的95245571标识效果数量是否为0。
	if chk==0 then return Duel.GetFlagEffect(tp,95245571)==0 end
end
-- ②效果的处理函数：注册一个直到回合结束时生效的全局效果，禁止双方发动场上连接怪兽的效果，并注册标识效果防止重复叠加。
function c95245571.caop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这个回合，场上的连接怪兽不能把效果发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(1,1)
	e1:SetValue(c95245571.aclimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向全局环境注册该发动封锁效果（持续到回合结束阶段）。
	Duel.RegisterEffect(e1,tp)
	-- 为发动玩家注册本回合的95245571标识效果（持续到回合结束阶段），避免同回合重复发动该效果。
	Duel.RegisterFlagEffect(tp,95245571,RESET_PHASE+PHASE_END,0,1)
end
-- 禁止发动判定函数：限制的是怪兽效果且发动来源为怪兽区中的连接怪兽。
function c95245571.aclimit(e,re,tp)
	local c=re:GetHandler()
	return re:IsActiveType(TYPE_MONSTER) and c:IsType(TYPE_LINK) and c:IsLocation(LOCATION_MZONE)
end
