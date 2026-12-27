--究極竜魔導師
-- 效果：
-- 「青眼究极龙」（或者「青眼」怪兽×3）＋「混沌」仪式怪兽
-- 这张卡不用融合召唤不能特殊召唤。
-- ①：对方把效果发动时才能发动（这个卡名的这个效果在1回合对魔法·陷阱·怪兽的效果每种各能发动1次）。那个发动无效并破坏。
-- ②：表侧表示的这张卡因对方从场上离开的场合才能发动。从自己的额外卡组·墓地把1只「青眼」怪兽或「混沌」仪式怪兽特殊召唤。
local s,id,o=GetID()
-- 注册卡片初始化效果：声明融合素材卡名「青眼究极龙」、添加苏生限制，并注册融合召唤限制、自定义融合素材及①②两个效果。
function s.initial_effect(c)
	-- 为卡片声明融合素材特定卡名「青眼究极龙」（23995346）。
	aux.AddMaterialCodeList(c,23995346)
	c:EnableReviveLimit()
	-- 这张卡不用融合召唤不能特殊召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 使用aux.fuslimit限制仅能通过融合召唤方式特殊召唤。
	e0:SetValue(aux.fuslimit)
	c:RegisterEffect(e0)
	-- 「青眼究极龙」（或者「青眼」怪兽×3）＋「混沌」仪式怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_FUSION_MATERIAL)
	e1:SetCondition(s.fcondition)
	e1:SetOperation(s.foperation)
	c:RegisterEffect(e1)
	-- ①：对方把效果发动时才能发动（这个卡名的这个效果在1回合对魔法·陷阱·怪兽的效果每种各能发动1次）。那个发动无效并破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"无效对方怪兽"
	e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.discon)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
	-- ②：表侧表示的这张卡因对方从场上离开的场合才能发动。从自己的额外卡组·墓地把1只「青眼」怪兽或「混沌」仪式怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"特召「青眼」怪兽或者「混沌」仪式怪兽"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- 融合素材过滤1：判断是否为「青眼究极龙」或可替代其的融合素材替代怪兽。
function s.ffilter1(c,fc)
	return c:IsFusionCode(23995346) or c:CheckFusionSubstitute(fc)
end
-- 融合素材过滤2：判断是否为「青眼」字段怪兽。
function s.ffilter2(c)
	return c:IsFusionSetCard(0xdd) and c:IsType(TYPE_MONSTER)
end
-- 融合素材过滤3：判断是否为「混沌」字段仪式怪兽。
function s.ffilter3(c)
	return c:IsFusionSetCard(0xcf) and c:IsAllTypes(TYPE_MONSTER+TYPE_RITUAL)
end
-- 总融合素材过滤：判断卡片能否作为这张卡的融合素材且满足任一素材类别。
function s.ffilter(c,fc)
	return c:IsCanBeFusionMaterial(fc) and (s.ffilter1(c,fc) or s.ffilter2(c) or s.ffilter3(c))
end
-- 4素材融合分支校验：在素材组sg中包含1只「混沌」仪式怪兽且其余3只均为「青眼」怪兽。
function s.f2filter3(c,sg)
	return s.ffilter3(c) and sg:IsExists(s.ffilter2,3,c)
end
-- 融合素材组合校验函数：检查素材数量为2或4、包含强制素材gc、满足调弦之魔术师与必须成为素材限制、额外怪兽区可用格数及附加限制。
function s.fcheck(sg,fc,tp,gc,chkf)
	local ct=#sg
	if ct~=2 and ct~=4 then return false end
	if gc and not sg:IsContains(gc) then return false end
	-- 排除违反调弦之魔术师（EFFECT_TUNE_MAGICIAN_F）融合素材限制的组合。
	if sg:IsExists(aux.TuneMagicianCheckX,1,nil,sg,EFFECT_TUNE_MAGICIAN_F) then return false end
	-- 检查素材组是否满足EFFECT_MUST_BE_FMATERIAL（必须成为融合素材）限制。
	if not aux.MustMaterialCheck(sg,tp,EFFECT_MUST_BE_FMATERIAL) then return false end
	-- 检查在不忽略场地校验时，将素材送离后自己场上仍有可用额外卡组怪兽出场格。
	if not (chkf==PLAYER_NONE or Duel.GetLocationCountFromEx(tp,tp,sg,fc)>0) then return false end
	-- 若存在全局aux.FCheckAdditional附加检查，则调用并校验通过。
	if aux.FCheckAdditional and not aux.FCheckAdditional(tp,sg,fc)
		-- 若存在全局aux.FGoalCheckAdditional附加检查，则调用并校验通过。
		or aux.FGoalCheckAdditional and not aux.FGoalCheckAdditional(tp,sg,fc) then return false end
	if ct==2 then
		-- 2素材融合分支校验：确认包含「青眼究极龙」（或替代怪兽）与「混沌」仪式怪兽各1只。
		return aux.gffcheck(sg,s.ffilter1,fc,s.ffilter3,nil)
	else
		return sg:IsExists(s.f2filter3,1,nil,sg)
	end
end
-- 自定义融合素材条件函数：在可用素材池g中检查是否存在符合s.fcheck的2至4只素材组合。
function s.fcondition(e,g,gc,chkf)
	local tp=e:GetHandlerPlayer()
	-- 若传入素材组为nil，则仅检查当前是否存在必须成为融合素材的全局限制。
	if g==nil then return aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_FMATERIAL) end
	local c=e:GetHandler()
	local mg=g:Filter(s.ffilter,nil,c)
	if gc and not mg:IsContains(gc) then return false end
	return mg:CheckSubGroup(s.fcheck,2,4,c,tp,gc,chkf)
end
-- 自定义融合素材操作函数：从素材池中让玩家选择符合s.fcheck的2至4只素材并设为融合素材。
function s.foperation(e,tp,eg,ep,ev,re,r,rp,gc,chkf)
	local c=e:GetHandler()
	local mg=eg:Filter(s.ffilter,nil,c)
	-- 向自己玩家发送提示：请选择要作为融合素材的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)  --"请选择要作为融合素材的卡"
	local g=mg:SelectSubGroup(tp,s.fcheck,false,2,4,c,tp,gc,chkf)
	-- 将所选素材组设置为本次融合召唤使用的融合素材。
	Duel.SetFusionMaterial(g)
end
-- 提供给「究极融合」等卡使用的特殊素材校验：要求恰好2只且为「青眼究极龙」本名＋「混沌」仪式怪兽。
function s.ultimate_fusion_check(tp,sg,fc)
	-- 检查素材组恰好2张且由「青眼究极龙」（严禁替代怪兽）与「混沌」仪式怪兽组成。
	return #sg==2 and aux.gffcheck(sg,Card.IsFusionCode,23995346,s.ffilter3,nil)
end
-- ①效果的发动条件：对方发动效果且本卡未因战破、该连锁可被无效，且本回合未对该效果种类（怪兽/魔法/陷阱）发动过本效果。
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认发动者为对方（rp==1-tp）、这张卡未处于战斗破坏状态且连锁ev可被无效。
	return rp==1-tp and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainNegatable(ev)
		-- 若是怪兽效果，检查本回合玩家是否尚未记录怪兽种类标识（id）。
		and ((re:IsActiveType(TYPE_MONSTER) and Duel.GetFlagEffect(tp,id)==0)
		-- 若是魔法效果，检查本回合玩家是否尚未记录魔法种类标识（id+o）。
		or (re:IsActiveType(TYPE_SPELL) and Duel.GetFlagEffect(tp,id+o)==0)
		-- 若是陷阱效果，检查本回合玩家是否尚未记录陷阱种类标识（id+o*2）。
		or (re:IsActiveType(TYPE_TRAP) and Duel.GetFlagEffect(tp,id+o*2)==0))
end
-- ①效果的发动信息与记录函数：登记CATEGORY_NEGATE、记录对应种类Flag并创建客户端提示（注：魔法与陷阱分支漏写了Duel.RegisterEffect，见第115/123行诊断），必要时登记CATEGORY_DESTROY。
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return true end
	-- 设置操作信息：连锁ev的发动对象属于CATEGORY_NEGATE（发动无效）。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:IsActiveType(TYPE_MONSTER) then
		-- 为自己玩家注册持续至回合结束的怪兽效果已发动标识（id）。
		Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
		-- ①效果中针对怪兽效果分支：创建并正确注册客户端提示效果“已对怪兽效果把「究极龙魔导师」的效果发动”。
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,3))  --"已对怪兽效果把「究极龙魔导师」的效果发动"
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
		e1:SetReset(RESET_PHASE+PHASE_END)
		e1:SetTargetRange(1,0)
		-- 将怪兽效果已发动的客户端提示效果注册到自己玩家上。
		Duel.RegisterEffect(e1,tp)
	elseif re:IsActiveType(TYPE_SPELL) then
		-- 为自己玩家注册持续至回合结束的魔法效果已发动标识（id+o）。
		Duel.RegisterFlagEffect(tp,id+o,RESET_PHASE+PHASE_END,0,1)
		-- 【脚本缺陷/YGO325】魔法效果分支创建了客户端提示效果e1（已对魔法效果把「究极龙魔导师」的效果发动），但漏写了Duel.RegisterEffect(e1,tp)，导致该效果成为悬空死效果、客户端不显示魔法效果已发动的提示图标；Flag本身已正常注册故次数限制不受影响。
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,4))  --"已对魔法效果把「究极龙魔导师」的效果发动"
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
		e1:SetReset(RESET_PHASE+PHASE_END)
		e1:SetTargetRange(1,0)
	elseif re:IsActiveType(TYPE_TRAP) then
		-- 为自己玩家注册持续至回合结束的陷阱效果已发动标识（id+o*2）。
		Duel.RegisterFlagEffect(tp,id+o*2,RESET_PHASE+PHASE_END,0,1)
		-- 【脚本缺陷/YGO325】陷阱效果分支创建了客户端提示效果e1（已对陷阱效果把「究极龙魔导师」的效果发动），但漏写了Duel.RegisterEffect(e1,tp)，导致该效果成为悬空死效果、客户端不显示陷阱效果已发动的提示图标；Flag本身已正常注册故次数限制不受影响。（后续同含②效果完整处理逻辑）
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,5))  --"已对陷阱效果把「究极龙魔导师」的效果发动"
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT)
		e1:SetReset(RESET_PHASE+PHASE_END)
		e1:SetTargetRange(1,0)
	end
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置操作信息：若发动效果的卡仍关联且可破坏，则登记CATEGORY_DESTROY。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ①效果的处理函数：使该连锁发动无效，成功后若发动卡仍关联则将其破坏。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试无效连锁ev的发动，成功后确认发动该效果的卡仍与其效果关联。
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 以效果原因破坏发动该效果的卡。
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
-- ②效果的发动条件：检查这张卡此前是否在自己场上表侧表示且因对方原因离场。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_ONFIELD)
		and c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousControler(tp) and c:GetReasonPlayer()==1-tp
end
-- ②效果特召过滤函数：筛选「青眼」怪兽或「混沌」仪式怪兽，满足可特召条件且墓地/额外卡组对应区域有空位。
function s.spfilter(c,e,tp)
	return (c:IsSetCard(0xdd) or c:IsSetCard(0xcf) and c:IsAllTypes(TYPE_MONSTER+TYPE_RITUAL))
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 若目标在墓地，则检查自己主要怪兽区仍有至少1个空格。
		and (c:IsLocation(LOCATION_GRAVE) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 若目标在额外卡组，则检查自己场上仍有可用于特召该额外怪兽的空格。
			or c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
end
-- ②效果的发动检测与信息设置：确认墓地或额外卡组存在合法怪兽并设置CATEGORY_SPECIAL_SUMMON操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地与额外卡组中是否存在至少1只满足spfilter的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己墓地或额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_EXTRA)
end
-- ②效果的处理函数：结合王家长眠之谷过滤，从自己墓地或额外卡组选择1只合法怪兽并特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地与额外卡组中选择1只满足spfilter且不受王家长眠之谷阻止的怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_EXTRA,0,1,1,nil,e,tp)
	if #g>0 then
		-- 将所选怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
