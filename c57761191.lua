--真竜機兵ダースメタトロン
-- 效果：
-- 这张卡通常召唤的场合，必须把3只怪兽解放作召唤，可以作为怪兽的代替而把自己场上的永续魔法·永续陷阱卡解放。
-- ①：这张卡不受原本种类（怪兽·魔法·陷阱）和为这张卡的上级召唤而解放的卡相同的卡的效果影响。
-- ②：上级召唤的这张卡被对方破坏的场合才能发动。地·水·炎·风属性的其中1只融合·同调·超量怪兽从额外卡组特殊召唤。
-- 【静态误报 / YGO252】脚本在第 124 行 c57761191.spfilter 中使用十六进制位掩码 c:IsAttribute(0xf)（等价于 ATTRIBUTE_EARTH|ATTRIBUTE_WATER|ATTRIBUTE_FIRE|ATTRIBUTE_WIND = 0x01|0x02|0x04|0x08）和 c:IsType(0x802040)（等价于 TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ）；静态分析引擎仅做常量名匹配未折叠十六进制字面量而误报。
function c57761191.initial_effect(c)
	-- 这张卡通常召唤的场合，必须把3只怪兽解放作召唤，可以作为怪兽的代替而把自己场上的永续魔法·永续陷阱卡解放。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_LIMIT_SUMMON_PROC)
	e1:SetCondition(c57761191.ttcon)
	e1:SetOperation(c57761191.ttop)
	e1:SetValue(SUMMON_TYPE_ADVANCE)
	c:RegisterEffect(e1)
	-- 禁止这张卡里侧盖放（上级里侧召唤）的程序限制效果，配合召唤规则确保只能按卡文规定解放3只表侧通常召唤
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_LIMIT_SET_PROC)
	e2:SetCondition(c57761191.setcon)
	c:RegisterEffect(e2)
	-- ①效果的前置素材检测（EFFECT_MATERIAL_CHECK）：在上级召唤时记录所解放祭品的原本种类（怪兽·魔法·陷阱）位掩码
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_MATERIAL_CHECK)
	e3:SetValue(c57761191.valcheck)
	c:RegisterEffect(e3)
	-- ①：这张卡不受原本种类（怪兽·魔法·陷阱）和为这张卡的上级召唤而解放的卡相同的卡的效果影响。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetCode(EVENT_SUMMON_SUCCESS)
	e4:SetCondition(c57761191.regcon)
	e4:SetOperation(c57761191.regop)
	e4:SetLabelObject(e3)
	c:RegisterEffect(e4)
	-- ②：上级召唤的这张卡被对方破坏的场合才能发动。地·水·炎·风属性的其中1只融合·同调·超量怪兽从额外卡组特殊召唤。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(57761191,1))  --"融合·同调·超量怪兽从额外卡组特殊召唤"
	e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetProperty(EFFECT_FLAG_DELAY)
	e5:SetCode(EVENT_DESTROYED)
	e5:SetCondition(c57761191.spcon)
	e5:SetTarget(c57761191.sptg)
	e5:SetOperation(c57761191.spop)
	c:RegisterEffect(e5)
end
-- 过滤函数：判断卡片是否为永续魔法/永续陷阱（TYPE_CONTINUOUS）且可因通常召唤而解放
function c57761191.otfilter(c)
	return c:IsType(TYPE_CONTINUOUS) and c:IsReleasable(REASON_SUMMON)
end
-- 3祭品通常召唤条件函数：检查自己场上怪兽祭品与可替代解放的永续魔陷卡数量组合是否满足共3张的要求
function c57761191.ttcon(e,c,minc)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取自己魔法·陷阱区所有满足 otfilter 的永续魔法·永续陷阱卡组
	local mg=Duel.GetMatchingGroup(c57761191.otfilter,tp,LOCATION_SZONE,0,nil)
	-- 判定至少有3张空位前提：如果怪兽区有空位且有3张以上永续魔陷可全部代替解放，则允许召唤
	return minc<=3 and (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and mg:GetCount()>=3
		-- 或者可解放1只怪兽且有至少2张永续魔陷卡代替其余祭品
		or Duel.CheckTribute(c,1) and mg:GetCount()>=2
		-- 或者可解放2只怪兽且有至少1张永续魔陷卡代替其余祭品
		or Duel.CheckTribute(c,2) and mg:GetCount()>=1
		-- 或者直接满足常规3只怪兽祭品（CheckTribute(c,3)）
		or Duel.CheckTribute(c,3))
end
-- 3祭品通常召唤操作函数：先询问/强制选择要代替怪兽解放的永续魔陷卡，不足3张时再选择怪兽祭品，最后统一设置素材并解放
function c57761191.ttop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 获取自己魔法·陷阱区可作为替代祭品解放的永续魔陷卡组
	local mg=Duel.GetMatchingGroup(c57761191.otfilter,tp,LOCATION_SZONE,0,nil)
	-- 获取自己怪兽区当前可用的空格数量
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local g=Group.CreateGroup()
	local ct=3
	-- 循环判断：当仍有可选永续魔陷卡，且在选完后剩余需要解放的怪兽祭品与格子数仍合法时继续
	while mg:GetCount()>0 and (ct>2 and Duel.CheckTribute(c,ct-2) or ct>1 and Duel.CheckTribute(c,ct-1) or ct>0 and ft>0)
		-- 若当前怪兽祭品不足 ct 只则必须继续选魔陷卡；否则弹窗询问玩家是否选择魔法·陷阱卡解放
		and (not Duel.CheckTribute(c,ct) or Duel.SelectYesNo(tp,aux.Stringid(57761191,0))) do  --"是否选择魔法·陷阱卡解放？"
		-- 向自己发送选择提示：请选择要解放的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
		local g1=mg:Select(tp,1,1,nil)
		g:Merge(g1)
		mg:Sub(g1)
		ct=ct-1
	end
	if g:GetCount()<3 then
		-- 若已选择的永续魔陷卡不足3张，则从场上选择剩余数量（3-已选数）的怪兽祭品
		local g2=Duel.SelectTribute(tp,c,3-g:GetCount(),3-g:GetCount())
		g:Merge(g2)
	end
	c:SetMaterial(g)
	-- 以通常召唤及素材原因（REASON_SUMMON+REASON_MATERIAL）将所选全部祭品解放
	Duel.Release(g,REASON_SUMMON+REASON_MATERIAL)
end
-- 禁止盖放条件函数：引擎预查询（c 为 nil）时返回 true，实际判定时返回 false 以禁止里侧放置
function c57761191.setcon(e,c,minc)
	if not c then return true end
	return false
end
-- 素材检测回调：遍历此次上级召唤所解放的每张卡，将它们的原本类型（GetOriginalType() & 0x7，即怪兽·魔法·陷阱）按位或合并后存入效果 label
function c57761191.valcheck(e,c)
	local g=c:GetMaterial()
	local typ=0
	local tc=g:GetFirst()
	while tc do
		typ=bit.bor(typ,bit.band(tc:GetOriginalType(),0x7))
		tc=g:GetNext()
	end
	e:SetLabel(typ)
end
-- 注册触发条件：确认这张卡是以高级召唤/上级召唤（SUMMON_TYPE_ADVANCE）的方式召唤成功
function c57761191.regcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- 上级召唤成功时的无连锁处理：读取 valcheck 记录的原本类型掩码，为自身注册对应的效果免疫，并按类型附加客户端提示标识
function c57761191.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local typ=e:GetLabelObject():GetLabel()
	-- ①：这张卡不受原本种类（怪兽·魔法·陷阱）和为这张卡的上级召唤而解放的卡相同的卡的效果影响。注册仅在怪兽区生效的 EFFECT_IMMUNE_EFFECT 单体永续效果，重置标志为标准离场/里侧重置。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetRange(LOCATION_MZONE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c57761191.efilter)
	e1:SetLabel(typ)
	c:RegisterEffect(e1)
	if bit.band(typ,TYPE_MONSTER)~=0 then
		c:RegisterFlagEffect(0,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(57761191,2))  --"解放怪兽卡上级召唤"
	end
	if bit.band(typ,TYPE_SPELL)~=0 then
		c:RegisterFlagEffect(0,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(57761191,3))  --"解放魔法卡上级召唤"
	end
	if bit.band(typ,TYPE_TRAP)~=0 then
		c:RegisterFlagEffect(0,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(57761191,4))  --"解放陷阱卡上级召唤"
	end
end
-- 效果免疫过滤函数：若发动效果的卡片原本种类与记录的解放卡类型掩码有交集，且效果拥有者不是自身，则不受该效果影响
function c57761191.efilter(e,te)
	return te:GetHandler():GetOriginalType()&e:GetLabel()~=0 and te:GetOwner()~=e:GetOwner()
end
-- ②效果发动条件：这张卡此前由自己控制且在怪兽区、是被上级召唤的，且破坏者（rp）是对方（1-tp）
function c57761191.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
		and c:IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- 过滤函数：判断额外卡组怪兽是否为地·水·炎·风属性（0xf）、融合·同调·超量怪兽（0x802040），且可被此效果特殊召唤到合法的额外怪兽区位置
function c57761191.spfilter(c,e,tp)
	return c:IsAttribute(0xf) and c:IsType(0x802040) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己场上是否有可用于将该额外卡组怪兽特殊召唤出来的空格（GetLocationCountFromEx）
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ②效果发动检测与操作信息设置：校验额外卡组存在满足条件的怪兽并标记特殊召唤操作
function c57761191.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己额外卡组是否存在至少1只满足 spfilter 条件的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c57761191.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 设置连锁操作信息：预计从自己额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果处理：从自己额外卡组选取1只满足条件的怪兽并以表侧表示特殊召唤
function c57761191.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己额外卡组选择1只满足 spfilter 条件的融合·同调·超量怪兽
	local g=Duel.SelectMatchingCard(tp,c57761191.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选的额外卡组怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
