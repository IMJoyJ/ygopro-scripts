--サラマンドラ・フュージョン
-- 效果：
-- 战士族·炎属性怪兽才能装备。这个卡名的③的效果1回合只能使用1次。
-- ①：装备怪兽的攻击力上升700。
-- ②：装备怪兽被战斗·效果破坏的场合，可以作为代替把这张卡破坏。
-- ③：这张卡给自己场上的融合怪兽装备中的场合才能发动。装备怪兽和这张卡送去墓地，把1只「炎之剑士」或者有那个卡名记述的融合怪兽当作融合召唤从额外卡组特殊召唤。
local s,id,o=GetID()
-- 注册卡片「飞龙炎融合」的全部效果，包括记录卡名记述、发动装备、装备限制、代破、③融合召唤效果以及提升攻击力效果。
function s.initial_effect(c)
	-- 声明本卡效果文本中记述了卡名「炎之剑士」(45231177)，供其他效果进行卡名记述检索与判定。
	aux.AddCodeList(c,45231177)
	-- 战士族·炎属性怪兽才能装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	-- 战士族·炎属性怪兽才能装备。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(s.eqlimit)
	c:RegisterEffect(e2)
	-- ②：装备怪兽被战斗·效果破坏的场合，可以作为代替把这张卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_DESTROY_REPLACE)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
	-- 这个卡名的③的效果1回合只能使用1次。③：这张卡给自己场上的融合怪兽装备中的场合才能发动。装备怪兽和这张卡送去墓地，把1只「炎之剑士」或者有那个卡名记述的融合怪兽当作融合召唤从额外卡组特殊召唤。【缺陷/YGO402】SetCategory仅设置了CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON，漏写了CATEGORY_TOGRAVE，与sptg第88行的SetOperationInfo及spop第94行的Duel.SendtoGrave不匹配；影响依赖IsHasCategory(CATEGORY_TOGRAVE)的效果判定与AI识别；应改为SetCategory(CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1,id)
	e4:SetTarget(s.sptg)
	e4:SetOperation(s.spop)
	c:RegisterEffect(e4)
	-- ①：装备怪兽的攻击力上升700。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_EQUIP)
	e5:SetCode(EFFECT_UPDATE_ATTACK)
	e5:SetValue(700)
	c:RegisterEffect(e5)
end
s.fusion_effect=true
-- 定义装备对象限制函数：仅允许种族为战士族且属性为炎属性的怪兽装备本卡。
function s.eqlimit(e,c)
	return c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_FIRE)
end
-- 定义发动时选取装备对象的过滤函数：必须是场上表侧表示的战士族·炎属性怪兽。
function s.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_FIRE)
end
-- 效果①（发动）的Target函数：校验转移对象合法性、检查场上是否存在可装备的战士族·炎属性怪兽，选择1只作为对象并登记装备操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) end
	-- 在chk==0发动前检测时，确认双方怪兽区域是否存在至少1只满足s.filter条件的表侧表示战士族·炎属性怪兽可作为对象。
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向操作玩家tp发送提示消息，提示其选择要装备的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家tp从双方怪兽区域中选择1只满足s.filter的怪兽作为本卡发动时的对象。
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记当前连锁的装备操作信息，标明操作对象为本卡自身、数量为1。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 效果①（发动）的Operation函数：处理时确认本卡与对象怪兽仍与效果关联且对象为表侧表示，然后执行装备。
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 由玩家tp将本卡作为装备卡装备给对象怪兽tc。
		Duel.Equip(tp,c,tc)
	end
end
-- 效果②（代破）的Target函数：判断本卡可被破坏、未处于破坏确认状态、装备怪兽因战斗或效果被破坏且本卡自身并非因代破而破坏时，允许适用代破。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local tg=c:GetEquipTarget()
	if chk==0 then return c:IsDestructable(e) and not c:IsStatus(STATUS_DESTROY_CONFIRMED)
		and tg and tg:IsReason(REASON_BATTLE+REASON_EFFECT) and not c:IsReason(REASON_REPLACE) end
	-- 弹出对话框询问玩家tp是否适用代破效果（提示语96为破坏代替默认提示）。
	return Duel.SelectEffectYesNo(tp,c,96)
end
-- 效果②（代破）的Operation函数：以效果破坏且代破原因破坏本卡自身，代替装备怪兽被破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 以REASON_EFFECT+REASON_REPLACE原因将本卡破坏。
	Duel.Destroy(e:GetHandler(),REASON_EFFECT+REASON_REPLACE)
end
-- 定义额外卡组可特殊召唤怪兽的过滤函数：必须是融合怪兽，卡名为「炎之剑士」或文本记述了「炎之剑士」，满足融合素材检查，能以融合召唤方式特殊召唤，且让装备怪兽qc离场后仍有可用的额外怪兽区/主怪兽区空位。
function s.ffilter(c,e,tp,qc)
	-- 判定候选卡是否为融合怪兽、卡名是否为45231177（「炎之剑士」）或记述了该卡名，并通过基础CheckFusionMaterial检查。
	return c:IsType(TYPE_FUSION) and (c:IsCode(45231177) or aux.IsCodeListed(c,45231177)) and c:CheckFusionMaterial()
		-- 判定候选卡能否被玩家tp以融合召唤方式特殊召唤，且假设装备怪兽qc离场后仍有足够区域供其从额外卡组特殊召唤。
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,qc,c)>0
end
-- 效果③（e4）的Target函数：检查存在装备怪兽qc、满足融合素材强制限制、额外卡组存在可召唤目标、本卡与qc控制者相同、qc为融合怪兽且双方均可送去墓地，并登记送墓与特殊召唤操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local qc=c:GetEquipTarget()
	-- 在chk==0时确认本卡存在装备怪兽qc，且当前没有必须作为融合素材的卡限制阻挡本次无素材融合召唤。
	if chk==0 then return qc and aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_FMATERIAL)
		-- 检查tp额外卡组中是否存在满足s.ffilter的「炎之剑士」或记述该卡名的融合怪兽（已按qc离场计算格子）。
		and Duel.IsExistingMatchingCard(s.ffilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,qc)
		and c:GetControler()==qc:GetControler() and qc:IsType(TYPE_FUSION)
		and qc:IsAbleToGrave() and c:IsAbleToGrave()
	end
	-- 登记当前连锁的送墓操作信息，标明将本卡c与装备怪兽qc共2张卡送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,Group.FromCards(c,qc),2,0,0)
	-- 登记当前连锁的特殊召唤操作信息，标明预计从tp额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果③（e4）的Operation函数：将本卡与装备怪兽送去墓地，确认两者均实际进入墓地后，从额外卡组选1只「炎之剑士」或其记述的融合怪兽当作融合召唤特殊召唤并完成正规召唤程序。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local qc=c:GetEquipTarget()
	-- 以效果原因将本卡c和装备怪兽qc送去墓地。【缺陷/YGO402】本行在e4的Operation中确定执行了Duel.SendtoGrave，但e4:SetCategory(第32行)仅写了CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON，漏写CATEGORY_TOGRAVE（尽管sptg第88行已登记SetOperationInfo）；这会导致依赖Effect.IsHasCategory(CATEGORY_TOGRAVE)的判定遗漏送墓类别；应在e4:SetCategory中补上CATEGORY_TOGRAVE。
	Duel.SendtoGrave(Group.FromCards(c,qc),REASON_EFFECT)
	-- 获取上一次送墓操作（Duel.SendtoGrave）实际操作到的卡片组。
	local g=Duel.GetOperatedGroup()
	local ct=g:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)
	if ct~=2 then return false end
	-- 再次检查是否存在必须作为融合素材的强制限制，防止处理时状态变化导致违反规则。
	if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_FMATERIAL) then return end
	-- 向玩家tp发送提示消息，提示其选择要特殊召唤的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从额外卡组选择1只满足s.ffilter条件的融合怪兽。
	local sg=Duel.SelectMatchingCard(tp,s.ffilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local tc=sg:GetFirst()
	if not tc then return end
	tc:SetMaterial(nil)
	-- 将选中的融合怪兽tc当作融合召唤（SUMMON_TYPE_FUSION）从额外卡组以表侧表示特殊召唤到tp场上。
	Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	tc:CompleteProcedure()
end
