--夢魔鏡の魘魔－ネイロス
-- 效果：
-- 属性不同的「梦魔镜」怪兽×2
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：只要这张卡在怪兽区域存在，这张卡的属性也当作「光」使用。
-- ②：场地区域有「黯黑之梦魔镜」存在，怪兽的效果发动时才能发动。那个效果无效。
-- ③：场地区域有「圣光之梦魔镜」存在的场合，把这张卡解放才能发动。从额外卡组把1只「梦魔镜的天魔-涅伊洛斯」守备表示特殊召唤。这个效果在对方回合也能发动。
function c37678339.initial_effect(c)
	-- 注册卡名记载列表：圣光之梦魔镜（74665651）、黯黑之梦魔镜（1050355）、梦魔镜的天魔-涅伊洛斯（35187185）。
	aux.AddCodeList(c,74665651,1050355,35187185)
	c:EnableReviveLimit()
	-- 添加融合召唤手续：需要2只满足ffilter条件（属性不同的「梦魔镜」怪兽）作为融合素材，允许替代素材（insf=true）。
	aux.AddFusionProcFunRep(c,c37678339.ffilter,2,true)
	-- ①：只要这张卡在怪兽区域存在，这张卡的属性也当作「光」使用。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_ADD_ATTRIBUTE)
	e1:SetValue(ATTRIBUTE_LIGHT)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：场地区域有「黯黑之梦魔镜」存在，怪兽的效果发动时才能发动。那个效果无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(37678339,0))  --"效果无效"
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,37678339)
	e2:SetCondition(c37678339.discon)
	e2:SetTarget(c37678339.distg)
	e2:SetOperation(c37678339.disop)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合只能使用1次。③：场地区域有「圣光之梦魔镜」存在的场合，把这张卡解放才能发动。从额外卡组把1只「梦魔镜的天魔-涅伊洛斯」守备表示特殊召唤。这个效果在对方回合也能发动。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(37678339,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,37678340)
	e3:SetCondition(c37678339.spcon)
	e3:SetCost(c37678339.spcost)
	e3:SetTarget(c37678339.sptg)
	e3:SetOperation(c37678339.spop)
	c:RegisterEffect(e3)
end
-- 融合素材过滤函数：要求素材属于「梦魔镜」（0x131）字段，且与已选素材sg中任意一张的融合属性均不相同（即属性不同的「梦魔镜」怪兽×2）。
function c37678339.ffilter(c,fc,sub,mg,sg)
	return c:IsFusionSetCard(0x131) and (not sg or not sg:IsExists(Card.IsFusionAttribute,1,c,c:GetFusionAttribute()))
end
-- ②效果发动条件函数：本卡未被战斗破坏确定、连锁发动的是怪兽效果、该连锁可被无效，且场地区域存在「黯黑之梦魔镜」。
function c37678339.discon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and re:IsActiveType(TYPE_MONSTER)
		-- 检查当前连锁ev的效果能否被无效，以及双方场地区域（LOCATION_FZONE）是否存在「黯黑之梦魔镜」（1050355）。
		and Duel.IsChainDisablable(ev) and Duel.IsEnvironment(1050355,PLAYER_ALL,LOCATION_FZONE)
end
-- ②效果目标函数：无额外发动前置要求，登记使连锁对象eg（1张卡）效果无效的操作信息。
function c37678339.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记当前连锁的操作信息：使正在发动的怪兽效果eg（1张）无效（CATEGORY_DISABLE）。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- ②效果处理函数：使对应连锁ev的效果无效。
function c37678339.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 执行使连锁ev的效果无效的处理。
	Duel.NegateEffect(ev)
end
-- ③效果发动条件函数：检查双方场地区域是否存在「圣光之梦魔镜」。
function c37678339.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查双方场地区域（LOCATION_FZONE）是否存在「圣光之梦魔镜」（74665651）。
	return Duel.IsEnvironment(74665651,PLAYER_ALL,LOCATION_FZONE)
end
-- ③效果代价函数：发动时将这张卡自身解放。
function c37678339.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 以代价原因（REASON_COST）将本卡自身解放。
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- ③效果特殊召唤过滤函数：筛选卡名为「梦魔镜的天魔-涅伊洛斯」（35187185）、可被特殊召唤且在指定怪兽离场后仍有合法额外卡组特招格子的怪兽。
function c37678339.spfilter(c,e,tp,mc)
	-- 【脚本缺陷/YGO311】IsCanBeSpecialSummoned(e,0,tp,false,false)省略了第6参数sumpos（默认POS_FACEUP），而spop仅以守备表示（POS_FACEUP_DEFENSE）特殊召唤；虽然目标「梦魔镜的天魔-涅伊洛斯」为融合怪兽非连接怪兽，但在存在限制守备表示特殊召唤等表示形式封锁效果时，会误判为可发动并在处理时无法完成守备表示特招。正确写法应显式传入POS_FACEUP_DEFENSE作为第6参数。
	return c:IsCode(35187185) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查在mc（发动检查时为将解放的自身，处理时为nil）离开后，tp场上是否有可将怪兽c从额外卡组特殊召唤的可用区域。
		and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- ③效果目标函数：发动时确认额外卡组存在满足spfilter条件的怪兽（计入自身解放后腾出的格子），并登记特招操作信息。
function c37678339.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可用性检查：检查tp额外卡组是否存在至少1只满足spfilter的怪兽，并将本卡自身作为即将离场的mc传入位置判定。
	if chk==0 then return Duel.IsExistingMatchingCard(c37678339.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,e:GetHandler()) end
	-- 登记当前连锁的操作信息：从tp额外卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ③效果处理函数：从额外卡组选择1只「梦魔镜的天魔-涅伊洛斯」并以表侧守备表示特殊召唤。
function c37678339.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向tp发送选卡提示信息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让tp从额外卡组选择1只满足spfilter条件的怪兽（此时本卡已解放，mc传nil）。
	local g=Duel.SelectMatchingCard(tp,c37678339.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
	if #g>0 then
		-- 将选中的怪兽g以表侧守备表示（POS_FACEUP_DEFENSE）特殊召唤到tp场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
